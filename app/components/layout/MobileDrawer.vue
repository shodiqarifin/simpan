<script setup lang="ts">
import type { UserProfile } from '~/stores/auth'

const props = defineProps<{ user: UserProfile }>()
const emit = defineEmits<{ close: [] }>()
const auth = useAuthStore()
const route = useRoute()

const navByRole: Record<string, { to: string; label: string; icon: string }[]> = {
  admin: [
    { to: '/admin/kelas', label: 'Kelas', icon: 'school' },
    { to: '/admin/guru', label: 'Guru', icon: 'users' },
    { to: '/admin/ortu', label: 'Orang Tua', icon: 'user' },
    { to: '/admin/pengaturan', label: 'Pengaturan', icon: 'settings' },
  ],
  kepsek: [
    { to: '/kepsek/dashboard', label: 'Ringkasan', icon: 'home' },
    { to: '/kepsek/rekap', label: 'Rekap Tabungan', icon: 'chart' },
    { to: '/kepsek/transaksi', label: 'Audit Transaksi', icon: 'receipt' },
  ],
  guru: [{ to: '/guru', label: 'Kelas Saya', icon: 'school' }],
  ortu: [{ to: '/ortu', label: 'Anak Saya', icon: 'users' }],
}

const roleLabels: Record<string, string> = {
  admin: 'Admin Sekolah',
  kepsek: 'Kepala Sekolah',
  guru: 'Guru',
  ortu: 'Orang Tua',
}

const items = computed(() => navByRole[props.user.role] ?? [])

function isActive(to: string) {
  if (to === '/guru') return route.path === '/guru' || route.path.startsWith('/guru/kelas')
  if (to === '/ortu') return route.path === '/ortu' || route.path.startsWith('/ortu/')
  return route.path.startsWith(to)
}

watch(() => route.path, () => emit('close'))

async function logout() {
  await auth.logout()
  emit('close')
  navigateTo('/login')
}
</script>

<template>
  <Teleport to="body">
    <div class="fixed inset-0 z-50 md:hidden" @click="emit('close')">
      <div class="absolute inset-0 bg-ink/40" />
      <Transition
        enter-active-class="transition duration-200 ease-out"
        enter-from-class="-translate-x-full"
        enter-to-class="translate-x-0"
        appear
      >
        <aside
          class="absolute left-0 top-0 bottom-0 w-72 bg-surface flex flex-col shadow-lg"
          @click.stop
        >
          <div class="flex items-center justify-between px-5 py-4 border-b border-rule">
            <UiLogo />
            <button @click="emit('close')" class="text-mute hover:text-ink">
              <UiIcon name="x" :size="18" />
            </button>
          </div>

          <nav class="flex-1 px-3 py-4 flex flex-col gap-0.5 overflow-y-auto">
            <NuxtLink
              v-for="item in items"
              :key="item.to"
              :to="item.to"
              :class="[
                'flex items-center gap-2.5 px-3 py-2.5 rounded-md text-sm font-medium transition-colors',
                isActive(item.to) ? 'bg-ink text-paper' : 'text-ink hover:bg-paper-2',
              ]"
            >
              <UiIcon :name="item.icon" :size="16" />
              {{ item.label }}
            </NuxtLink>
          </nav>

          <div class="px-3 pb-5 border-t border-rule pt-4">
            <div class="flex items-center gap-2.5 px-2 mb-2">
              <UiAvatar :name="user.full_name" :size="32" />
              <div class="flex-1 min-w-0">
                <p class="text-sm font-medium text-ink truncate">{{ user.full_name }}</p>
                <p class="text-xs text-mute">{{ roleLabels[user.role] }}</p>
              </div>
            </div>
            <NuxtLink
              to="/akun"
              :class="[
                'w-full flex items-center gap-2 px-3 py-2 rounded-md text-sm transition-colors',
                route.path === '/akun' ? 'text-ink bg-paper-2' : 'text-mute hover:text-ink hover:bg-paper-2',
              ]"
            >
              <UiIcon name="user" :size="15" />
              Akun Saya
            </NuxtLink>
            <button
              @click="logout"
              class="w-full flex items-center gap-2 px-3 py-2 rounded-md text-sm text-mute hover:text-ink hover:bg-paper-2 transition-colors"
            >
              <UiIcon name="log-out" :size="15" />
              Keluar
            </button>
          </div>
        </aside>
      </Transition>
    </div>
  </Teleport>
</template>
