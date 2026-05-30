export interface Student {
  id: string
  school_id: string
  class_id: string
  full_name: string
  nis: string
  access_code: string
  balance: number
  last_transaction_date: string | null
  created_at: string
}

const CACHE_TTL = 60_000

export const useStudentsStore = defineStore('students', () => {
  const supabase = useSupabaseClient()
  const items = ref<Student[]>([])

  let cachedClassId = ''
  let classLastFetchedAt = 0
  let allLastFetchedAt = 0

  async function fetchByClass(classId: string) {
    if (classId === cachedClassId && Date.now() - classLastFetchedAt < CACHE_TTL) return
    const { data } = await supabase
      .from('students')
      .select('*')
      .eq('class_id', classId)
      .order('full_name')
    items.value = (data ?? []) as unknown as Student[]
    cachedClassId = classId
    classLastFetchedAt = Date.now()
  }

  async function fetchAll() {
    if (Date.now() - allLastFetchedAt < CACHE_TTL) return
    const auth = useAuthStore()
    const { data } = await supabase
      .from('students')
      .select('*')
      .eq('school_id', auth.profile!.school_id)
      .order('full_name')
    items.value = (data ?? []) as unknown as Student[]
    allLastFetchedAt = Date.now()
  }

  function invalidate() {
    cachedClassId = ''
    classLastFetchedAt = 0
    allLastFetchedAt = 0
  }

  async function create(payload: Pick<Student, 'full_name' | 'nis' | 'class_id'>) {
    const auth = useAuthStore()
    const { data, error } = await supabase
      .from('students')
      .insert({ full_name: payload.full_name, nis: payload.nis, class_id: payload.class_id, school_id: auth.profile!.school_id })
      .select()
      .single()
    if (error) throw error
    if (data) items.value.push({ ...(data as unknown as Student), balance: 0 })
    invalidate()
    return data
  }

  async function update(id: string, payload: Pick<Student, 'full_name' | 'nis'>) {
    const { data, error } = await supabase
      .from('students')
      .update({ full_name: payload.full_name, nis: payload.nis })
      .eq('id', id)
      .select()
      .single()
    if (error) throw error
    const idx = items.value.findIndex(s => s.id === id)
    if (idx !== -1 && data) items.value[idx] = { ...items.value[idx], ...(data as unknown as Student) }
    return data
  }

  async function regenerateCode(studentId: string) {
    const { data, error } = await supabase
      .rpc('regenerate_access_code', { p_student_id: studentId })
    if (error) throw error
    const item = items.value.find(s => s.id === studentId)
    if (item) item.access_code = data
    return data as string
  }

  function byId(id: string) {
    return items.value.find(s => s.id === id)
  }

  return { items, fetchByClass, fetchAll, create, update, regenerateCode, byId, invalidate }
})
