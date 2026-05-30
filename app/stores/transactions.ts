export interface Transaction {
  id: string
  student_id: string
  school_id: string
  type: 'deposit' | 'withdrawal'
  amount: number
  balance_after: number
  note: string | null
  recorded_by: string
  transaction_date: string
  created_at: string
  student_name?: string
  student_nis?: string
  class_name?: string
  recorder_name?: string
}

export const useTransactionsStore = defineStore('transactions', () => {
  const supabase = useSupabaseClient()
  const items = ref<Transaction[]>([])

  async function fetchByStudent(studentId: string) {
    const { data } = await supabase
      .from('transactions')
      .select('*')
      .eq('student_id', studentId)
      .order('created_at', { ascending: false })
    items.value = (data ?? []) as unknown as Transaction[]
  }

  const TX_LIMIT = 200

  async function fetchAll(filters?: {
    studentName?: string
    type?: string
    classId?: string
    from?: string
    to?: string
  }) {
    const auth = useAuthStore()
    // Use !inner join when filtering by class so PostgREST filters parent rows
    const studentJoin = filters?.classId ? 'students!inner' : 'students'
    let q = supabase
      .from('transactions')
      .select(`
        *,
        student:${studentJoin}(full_name, nis, class_id, classes(name)),
        recorder:users(full_name)
      `)
      .eq('school_id', auth.profile!.school_id)
      .order('created_at', { ascending: false })
      .limit(TX_LIMIT)

    if (filters?.type && filters.type !== 'all') q = q.eq('type', filters.type)
    if (filters?.classId) q = q.eq('students.class_id', filters.classId)
    if (filters?.from) q = q.gte('transaction_date', filters.from)
    if (filters?.to) q = q.lte('transaction_date', filters.to)

    const { data } = await q
    items.value = (data ?? []).map((t: any) => ({
      ...t,
      student_name: t.student?.full_name ?? '—',
      student_nis: t.student?.nis ?? '',
      class_name: t.student?.classes?.name ?? '—',
      recorder_name: t.recorder?.full_name ?? '—',
    }))
  }

  async function add(payload: {
    student_id: string
    type: 'deposit' | 'withdrawal'
    amount: number
    note?: string
    transaction_date: string
  }) {
    const { data, error } = await supabase.rpc('record_transaction', {
      p_student_id: payload.student_id,
      p_type: payload.type,
      p_amount: payload.amount,
      p_note: payload.note ?? undefined,
      p_transaction_date: payload.transaction_date,
    })
    if (error) throw new Error(error.message)
    await fetchByStudent(payload.student_id)
    return data as unknown as Transaction
  }

  return { items, fetchByStudent, fetchAll, add }
})
