export interface UserProfile {
  id: string
  school_id: string
  full_name: string
  role: 'admin' | 'kepsek' | 'guru' | 'ortu'
  created_at: string
}

export const useAuthStore = defineStore('auth', () => {
  const supabase = useSupabaseClient()
  const user = useSupabaseUser()
  const profile = ref<UserProfile | null>(null)

  async function fetchProfile() {
    const { data: { user: currentUser } } = await supabase.auth.getUser()
    if (!currentUser) { profile.value = null; return }
    const { data, error } = await supabase
      .from('users')
      .select('*')
      .eq('id', currentUser.id)
      .single()
    if (error) {
      console.error('[fetchProfile error]', JSON.stringify(error))
      throw error
    }
    profile.value = data as unknown as UserProfile | null
  }

  async function login(email: string, password: string) {
    const { error } = await supabase.auth.signInWithPassword({ email, password })
    if (error) throw error
    await fetchProfile()
    return profile.value
  }

  async function logout() {
    await supabase.auth.signOut()
    profile.value = null
  }

  return { user, profile, login, logout, fetchProfile }
})
