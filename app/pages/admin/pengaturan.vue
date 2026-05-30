<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const { push } = useToast()

const school = ref<any>(null)
const saving = ref(false)
const form = reactive({ name: '', address: '', founded_year: '' })

const kepsekList = ref<{ id: string; full_name: string; email: string }[]>([])

const showCreateKepsek = ref(false)
const createForm = reactive({ full_name: '', email: '', password: '' })
const creating = ref(false)

const showResetModal = ref(false)
const resetTarget = ref<{ id: string; full_name: string } | null>(null)
const resetPassword = ref('')
const resetting = ref(false)

async function fetchData() {
  const [schoolRes, kepsekRes] = await Promise.all([
    supabase.from('schools').select('*').eq('id', auth.profile!.school_id).single(),
    supabase.from('users').select('id, full_name, email').eq('school_id', auth.profile!.school_id).eq('role', 'kepsek'),
  ])
  if (schoolRes.data) {
    school.value = schoolRes.data
    form.name = schoolRes.data.name ?? ''
    form.address = schoolRes.data.address ?? ''
    form.founded_year = schoolRes.data.founded_year ?? ''
  }
  kepsekList.value = kepsekRes.data ?? []
}

await fetchData()

async function saveSchool() {
  saving.value = true
  try {
    await supabase
      .from('schools')
      .update({ name: form.name, address: form.address, founded_year: form.founded_year })
      .eq('id', auth.profile!.school_id)
    push('Profil sekolah disimpan.', 'accent')
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    saving.value = false
  }
}

async function createKepsek() {
  if (!createForm.full_name.trim() || !createForm.email.trim() || !createForm.password.trim()) return
  creating.value = true
  try {
    const { error } = await supabase.rpc('create_school_user', {
      p_email: createForm.email,
      p_password: createForm.password,
      p_full_name: createForm.full_name,
      p_role: 'kepsek',
    })
    if (error) throw error
    push(`Akun ${createForm.full_name} berhasil dibuat.`, 'accent')
    showCreateKepsek.value = false
    createForm.full_name = ''
    createForm.email = ''
    createForm.password = ''
    await fetchData()
  } catch (e: any) {
    push(e.message ?? 'Gagal membuat akun.', 'ink')
  } finally {
    creating.value = false
  }
}

function openReset(kepsek: { id: string; full_name: string }) {
  resetTarget.value = kepsek
  resetPassword.value = ''
  showResetModal.value = true
}

async function doReset() {
  if (!resetPassword.value || resetPassword.value.length < 8) {
    push('Kata sandi minimal 8 karakter.', 'ink')
    return
  }
  resetting.value = true
  try {
    const { error } = await supabase.rpc('reset_school_user_password', {
      p_user_id: resetTarget.value!.id,
      p_password: resetPassword.value,
    })
    if (error) throw error
    push(`Kata sandi ${resetTarget.value!.full_name} berhasil direset.`, 'accent')
    showResetModal.value = false
    resetPassword.value = ''
  } catch (e: any) {
    push(e.message ?? 'Gagal reset kata sandi.', 'ink')
  } finally {
    resetting.value = false
  }
}
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="MANAJEMEN"
      title="Pengaturan Sekolah"
      subtitle="Informasi umum sekolah dan akun administratif."
    />

    <div class="max-w-xl space-y-6">
      <!-- Profil Sekolah -->
      <UiCard>
        <h2 class="font-serif text-[22px] text-ink mb-4">Profil Sekolah</h2>
        <div class="space-y-4">
          <UiField label="Nama Sekolah" required>
            <UiInput v-model="form.name" placeholder="SD Negeri 01 Menteng" />
          </UiField>
          <UiField label="Alamat">
            <UiTextarea v-model="form.address" placeholder="Jl. Besuki No. 4, Menteng, Jakarta Pusat" :rows="3" />
          </UiField>
          <UiField label="Tahun Berdiri">
            <UiInput v-model="form.founded_year" placeholder="1934" />
          </UiField>
          <UiBtn @click="saveSchool" :loading="saving" :disabled="saving">Simpan Perubahan</UiBtn>
        </div>
      </UiCard>

      <!-- Akun Administratif -->
      <UiCard>
        <h2 class="font-serif text-[22px] text-ink mb-4">Akun Administratif</h2>
        <div class="space-y-0 divide-y divide-rule">
          <!-- Admin (current user) -->
          <div class="flex items-center justify-between py-3">
            <div>
              <p class="text-sm font-medium text-ink">{{ auth.profile?.full_name }}</p>
              <p class="text-xs text-mute">Anda — Admin Sekolah</p>
            </div>
            <NuxtLink to="/akun">
              <UiBtn variant="ghost" size="sm">Ubah Sandi</UiBtn>
            </NuxtLink>
          </div>

          <!-- Kepsek rows -->
          <div
            v-for="kepsek in kepsekList"
            :key="kepsek.id"
            class="flex items-center justify-between py-3"
          >
            <div>
              <p class="text-sm font-medium text-ink">{{ kepsek.full_name }}</p>
              <p class="text-xs text-mute">Kepala Sekolah · {{ kepsek.email }}</p>
            </div>
            <UiBtn variant="ghost" size="sm" @click="openReset(kepsek)">Reset Sandi</UiBtn>
          </div>

          <!-- Empty state: belum ada kepsek -->
          <div v-if="!kepsekList.length" class="py-3 flex items-center justify-between">
            <p class="text-sm text-mute italic">Belum ada akun Kepala Sekolah.</p>
            <UiBtn variant="ghost" size="sm" icon="plus" @click="showCreateKepsek = true">
              Tambah
            </UiBtn>
          </div>

          <!-- Tombol tambah kepsek kedua jika sudah ada tapi mau tambah lagi -->
          <div v-else class="pt-3">
            <button
              @click="showCreateKepsek = true"
              class="text-xs text-mute hover:text-ink transition-colors underline underline-offset-2"
            >
              + Tambah Kepala Sekolah
            </button>
          </div>
        </div>
      </UiCard>

      <!-- Zona Bahaya -->
      <div class="border border-accent/30 bg-warn-bg rounded-lg p-5">
        <h2 class="font-serif text-[22px] text-ink mb-2">Zona Bahaya</h2>
        <p class="text-sm text-mute mb-4">
          Ekspor seluruh data tahun lalu sebelum menghapusnya dari sistem.
          Aksi ini tidak dapat dibatalkan.
        </p>
        <UiBtn variant="danger" size="sm">Ekspor & Hapus Data Tahun Lalu</UiBtn>
      </div>
    </div>

    <!-- Modal Buat Kepsek -->
    <UiModal :open="showCreateKepsek" title="Tambah Kepala Sekolah" @close="showCreateKepsek = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="createForm.full_name" placeholder="Nama lengkap kepala sekolah" />
        </UiField>
        <UiField label="Email" required>
          <UiInput v-model="createForm.email" type="email" icon="user" placeholder="kepsek@sekolah.sch.id" />
        </UiField>
        <UiField label="Kata Sandi Awal" required hint="Beritahu kepala sekolah kata sandi ini.">
          <UiInput v-model="createForm.password" type="text" icon="key" placeholder="min. 8 karakter" />
        </UiField>
        <UiAlert tone="info">
          Akun langsung aktif. Kepala Sekolah dapat mengubah kata sandi setelah login pertama.
        </UiAlert>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showCreateKepsek = false">Batal</UiBtn>
        <UiBtn @click="createKepsek" :loading="creating" :disabled="creating">Buat Akun</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Reset Sandi Kepsek -->
    <UiModal :open="showResetModal" title="Reset Kata Sandi" size="sm" @close="showResetModal = false">
      <p class="text-sm text-mute mb-4">
        Atur kata sandi baru untuk <strong class="text-ink">{{ resetTarget?.full_name }}</strong>.
        Beritahu mereka kata sandi baru ini setelah direset.
      </p>
      <UiField label="Kata Sandi Baru" required>
        <UiInput
          v-model="resetPassword"
          type="text"
          icon="key"
          placeholder="min. 8 karakter"
          :disabled="resetting"
        />
      </UiField>
      <template #footer>
        <UiBtn variant="ghost" @click="showResetModal = false">Batal</UiBtn>
        <UiBtn @click="doReset" :loading="resetting" :disabled="resetting">Reset Sandi</UiBtn>
      </template>
    </UiModal>
  </div>
</template>
