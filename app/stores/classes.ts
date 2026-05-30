export interface Class {
  id: string
  school_id: string
  name: string
  grade: number
  teacher_id: string | null
  teacher_name?: string
  student_count?: number
  total_balance?: number
  created_at: string
}

const CACHE_TTL = 60_000

export const useClassesStore = defineStore('classes', () => {
  const supabase = useSupabaseClient()
  const items = ref<Class[]>([])
  const myItems = ref<Class[]>([])

  let allLastFetchedAt = 0
  let myClassesLastFetchedFor = ''
  let myClassesLastFetchedAt = 0

  async function fetchAll() {
    if (Date.now() - allLastFetchedAt < CACHE_TTL) return
    const { data } = await supabase
      .from('classes')
      .select(`
        *,
        teacher:users!teacher_id(full_name),
        students(count)
      `)
      .order('grade')
    items.value = (data ?? []).map((c: any) => ({
      ...c,
      teacher_name: c.teacher?.full_name ?? null,
      student_count: c.students?.[0]?.count ?? 0,
    }))
    allLastFetchedAt = Date.now()
  }

  async function fetchMyClasses(teacherId: string) {
    if (teacherId === myClassesLastFetchedFor && Date.now() - myClassesLastFetchedAt < CACHE_TTL) return
    const { data } = await supabase
      .from('teacher_classes')
      .select(`
        class:classes(
          *,
          students(count)
        )
      `)
      .eq('user_id', teacherId)
    myItems.value = (data ?? []).map((tc: any) => ({
      ...tc.class,
      student_count: tc.class?.students?.[0]?.count ?? 0,
    }))
    myClassesLastFetchedFor = teacherId
    myClassesLastFetchedAt = Date.now()
  }

  function invalidate() {
    allLastFetchedAt = 0
    myClassesLastFetchedFor = ''
    myClassesLastFetchedAt = 0
    myItems.value = []
  }

  async function create(payload: Pick<Class, 'name' | 'grade' | 'teacher_id'>) {
    const auth = useAuthStore()
    const { data, error } = await supabase
      .from('classes')
      .insert({ name: payload.name, grade: payload.grade, teacher_id: payload.teacher_id ?? null, school_id: auth.profile!.school_id })
      .select()
      .single()
    if (error) throw error
    allLastFetchedAt = 0
    await fetchAll()
    return data
  }

  async function update(id: string, payload: Pick<Class, 'name' | 'grade' | 'teacher_id'>) {
    const { data, error } = await supabase
      .from('classes')
      .update({ name: payload.name, grade: payload.grade, teacher_id: payload.teacher_id ?? null })
      .eq('id', id)
      .select()
      .single()
    if (error) throw error
    const idx = items.value.findIndex(c => c.id === id)
    if (idx !== -1 && data) items.value[idx] = { ...items.value[idx], ...(data as unknown as Class) }
    return data
  }

  function byId(id: string) {
    return items.value.find(c => c.id === id)
  }

  async function destroy(id: string) {
    const { error } = await supabase.from('classes').delete().eq('id', id)
    if (error) throw error
    items.value = items.value.filter(c => c.id !== id)
  }

  return { items, myItems, fetchAll, fetchMyClasses, create, update, destroy, byId, invalidate }
})
