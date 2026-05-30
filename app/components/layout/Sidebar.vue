<script setup lang="ts">
import type { UserProfile } from '~/stores/auth'

const props = defineProps<{ user: UserProfile }>()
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

async function logout() {
  await auth.logout()
  navigateTo('/login')
}
</script>

<template>
  <aside class="hidden md:flex flex-col w-[260px] h-screen sticky top-0 bg-surface border-r border-rule flex-shrink-0 overflow-y-auto">
    <!-- Logo -->
    <div class="px-5 py-5 border-b border-rule">
      <UiLogo />
    </div>

    <!-- Nav -->
    <nav class="flex-1 px-3 py-4 flex flex-col gap-0.5">
      <NuxtLink
        v-for="item in items"
        :key="item.to"
        :to="item.to"
        :class="[
          'flex items-center gap-2.5 px-3 py-2.5 rounded-md text-sm font-medium transition-colors',
          isActive(item.to)
            ? 'bg-ink text-paper'
            : 'text-ink hover:bg-paper-2',
        ]"
      >
        <UiIcon :name="item.icon" :size="16" />
        {{ item.label }}
      </NuxtLink>
    </nav>

    <!-- User -->
    <div class="px-3 pb-4 border-t border-rule pt-4">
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
</template>
