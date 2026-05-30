import { roleHome } from '~/utils/roleHome'

export default defineNuxtRouteMiddleware(async (to) => {
  const publicPaths = ['/login']
  const isPublic = publicPaths.includes(to.path) || to.path.startsWith('/akses/')
  if (isPublic) return

  const user = useSupabaseUser()
  if (!user.value) {
    // useSupabaseUser() can be null before session rehydration — verify with a real API call
    const client = useSupabaseClient()
    const { data } = await client.auth.getUser()
    if (!data.user) return navigateTo('/login')
  }

  const auth = useAuthStore()
  if (!auth.profile) {
    try {
      await auth.fetchProfile()
    } catch {
      // Network/DB error fetching profile — don't redirect, let page handle it
      return
    }
  }
  if (!auth.profile) return navigateTo('/login')

  const role = auth.profile.role

  if (to.path === '/' || to.path === '/dashboard') {
    return navigateTo(roleHome[role])
  }

  const sharedPaths = ['/akun']
  if (sharedPaths.includes(to.path)) return

  const prefix = to.path.split('/')[1] ?? ''
  if (prefix !== role) {
    return navigateTo(roleHome[role])
  }
})
