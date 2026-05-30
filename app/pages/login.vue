<script setup lang="ts">
import { roleHome } from '~/utils/roleHome'

definePageMeta({ layout: 'auth' })

const auth = useAuthStore()
const { push } = useToast()

const activeTab = ref<'akun' | 'kode'>('akun')
const form = reactive({ email: '', password: '' })
const code = ref('')
const loading = ref(false)
const error = ref('')

const demoRoles = [
  { id: 'admin', label: 'Admin Sekolah', icon: 'settings', email: 'admin@simpan.demo', password: 'demo1234' },
  { id: 'kepsek', label: 'Kepala Sekolah', icon: 'school', email: 'kepsek@simpan.demo', password: 'demo1234' },
  { id: 'guru', label: 'Guru', icon: 'users', email: 'guru1@simpan.demo', password: 'demo1234' },
  { id: 'ortu', label: 'Orang Tua', icon: 'user', email: 'ortu@simpan.demo', password: 'demo1234' },
]

const demoCodes = [
  { code: '8HHTHH', name: 'Andi Pratama' },
  { code: 'GGJ4LB', name: 'Bintang Ramadhan' },
  { code: '69NP6W', name: 'Citra Dewi' },
]

function selectDemo(role: typeof demoRoles[0]) {
  form.email = role.email
  form.password = role.password
  error.value = ''
}

async function handleLogin() {
  error.value = ''
  if (!form.email || !form.password) {
    error.value = 'Email dan kata sandi harus diisi.'
    return
  }
  loading.value = true
  try {
    const profile = await auth.login(form.email, form.password)
    push(`Selamat datang, ${profile?.full_name ?? 'Pengguna'}.`, 'accent')
    await navigateTo(roleHome[profile?.role ?? 'guru'])
  } catch (e: any) {
    error.value = e?.message ?? 'Email atau kata sandi tidak cocok.'
  } finally {
    loading.value = false
  }
}

async function handleCodeAccess() {
  error.value = ''
  const cleaned = code.value.trim().toUpperCase()
  if (cleaned.length !== 6) {
    error.value = 'Kode harus 6 karakter.'
    return
  }
  loading.value = true
  await navigateTo(`/akses/${cleaned}`)
}

function handleCodeInput(val: string) {
  code.value = val.replace(/[^A-Z0-9]/gi, '').toUpperCase().slice(0, 6)
}
</script>

<template>
  <div class="w-full max-w-[480px]">
    <!-- Eyebrow -->
    <p class="text-eyebrow text-mute/70 uppercase tracking-widest mb-5">Masuk ke Aplikasi</p>

    <!-- Heading -->
    <h1 class="font-serif text-[36px] md:text-[56px] leading-[1.05] text-ink">
      Selamat datang
    </h1>
    <h1 class="font-serif text-[36px] md:text-[56px] leading-[1.05] italic text-accent mb-5">
      kembali.
    </h1>

    <!-- Description -->
    <p class="text-[15px] text-mute leading-relaxed mb-7">
      Pilih cara masuk. Orang tua dapat menggunakan
      <strong class="text-ink font-semibold">kode unik 6 karakter</strong>
      yang diberikan oleh guru kelas, tanpa perlu mendaftar.
    </p>

    <!-- Tab Switcher -->
    <div class="flex border border-rule-strong rounded-md p-1 mb-6 bg-paper-2">
      <button
        @click="activeTab = 'akun'; error = ''"
        :class="[
          'flex-1 py-2 text-[13.5px] font-medium rounded transition-all',
          activeTab === 'akun' ? 'bg-surface text-ink shadow-sm' : 'text-mute hover:text-ink',
        ]"
      >
        Masuk dengan Akun
      </button>
      <button
        @click="activeTab = 'kode'; error = ''"
        :class="[
          'flex-1 py-2 text-[13.5px] font-medium rounded transition-all',
          activeTab === 'kode' ? 'bg-surface text-ink shadow-sm' : 'text-mute hover:text-ink',
        ]"
      >
        Akses dengan Kode
      </button>
    </div>

    <!-- Error Alert -->
    <UiAlert v-if="error" tone="warn" class="mb-4">{{ error }}</UiAlert>

    <!-- Account Login Form -->
    <form v-if="activeTab === 'akun'" @submit.prevent="handleLogin" class="space-y-4">
      <UiField label="Email">
        <UiInput
          v-model="form.email"
          type="email"
          icon="user"
          placeholder="nama@sekolah.sch.id"
          autocomplete="email"
          :disabled="loading"
        />
      </UiField>

      <UiField label="Kata Sandi">
        <UiInput
          v-model="form.password"
          type="password"
          icon="key"
          placeholder="••••••••"
          autocomplete="current-password"
          :disabled="loading"
        />
      </UiField>

      <UiBtn type="submit" size="lg" class="w-full" :loading="loading" :disabled="loading">
        {{ loading ? 'Memverifikasi…' : 'Masuk' }}
      </UiBtn>
    </form>

    <!-- Code Access Form -->
    <form v-else @submit.prevent="handleCodeAccess" class="space-y-4">
      <UiField label="Kode Akses" for="code-akses" hint="Kode 6 karakter yang diberikan oleh guru kelas Anda.">
        <input
          id="code-akses"
          name="code-akses"
          :value="code"
          @input="handleCodeInput(($event.target as HTMLInputElement).value)"
          type="text"
          maxlength="6"
          placeholder="ABC123"
          :disabled="loading"
          class="w-full px-4 py-3 border border-rule-strong bg-surface text-center font-mono text-[18px] font-semibold tracking-[0.3em] uppercase text-ink placeholder:text-mute/40 placeholder:tracking-[0.3em] focus:outline-none focus:border-ink focus:shadow-[0_0_0_3px_rgba(22,21,18,0.08)] rounded-md transition-all disabled:opacity-50"
        />
      </UiField>

      <UiAlert tone="info">
        Belum punya kode? Kode unik diberikan oleh wali kelas anak Anda. Kode ini bersifat rahasia dan hanya digunakan untuk melihat saldo serta riwayat tabungan.
      </UiAlert>

      <UiBtn type="submit" size="lg" class="w-full" :loading="loading" :disabled="loading">
        {{ loading ? 'Memeriksa kode…' : 'Lihat Tabungan Anak' }}
      </UiBtn>

      <!-- Demo codes -->
      <div class="flex flex-wrap gap-2 pt-1">
        <button
          v-for="d in demoCodes"
          :key="d.code"
          type="button"
          @click="code = d.code"
          class="px-3 py-1.5 text-xs font-mono border border-rule-strong rounded-sm text-mute hover:border-ink hover:text-ink transition-colors"
        >
          {{ d.code }} · {{ d.name }}
        </button>
      </div>
    </form>

    <!-- Demo Section -->
    <div v-if="activeTab === 'akun'" class="mt-6">
      <div class="relative flex items-center mb-4">
        <div class="flex-1 border-t border-rule" />
        <span class="mx-3 text-xs text-mute whitespace-nowrap">Atau masuk cepat sebagai demo</span>
        <div class="flex-1 border-t border-rule" />
      </div>
      <div class="grid grid-cols-2 gap-2">
        <button
          v-for="role in demoRoles"
          :key="role.id"
          type="button"
          @click="selectDemo(role)"
          :class="[
            'flex items-center gap-2.5 px-4 py-3 border text-sm font-medium transition-all rounded-md',
            form.email === role.email
              ? 'border-accent text-accent bg-accent-soft'
              : 'border-rule-strong text-ink bg-surface hover:border-ink/40',
          ]"
        >
          <UiIcon :name="role.icon" :size="15" class="opacity-60 flex-shrink-0" />
          {{ role.label }}
        </button>
      </div>
    </div>

    <!-- Footer -->
    <p class="text-xs text-center text-mute/50 mt-8 flex flex-wrap flex-col">
      <span>
        Open source · MIT License ·
        <a href="https://github.com/simpan-tabungan" class="underline hover:text-mute transition-colors">
          github.com/simpan-tabungan
        </a>
      </span>
      <a href="https://trakteer.id/shodiq_arifin" target="_blank" rel="noopener" class="mt-2 flex justify-center">
        <img src="https://cdn.trakteer.id/images/embed/trbtn-red-1.png" height="36" alt="Trakteer" class="h-8 opacity-80 hover:opacity-100 transition-opacity" />
      </a>
    </p>
  </div>
</template>
