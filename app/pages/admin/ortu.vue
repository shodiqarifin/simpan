<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const { push } = useToast()

interface OrtuUser {
  id: string
  full_name: string
  email: string
  children: { student_id: string; student_name: string; class_name: string }[]
}

const ortuList = ref<OrtuUser[]>([])
const loading = ref(true)

// Tambah
const showAddModal = ref(false)
const adding = ref(false)
const addForm = reactive({ full_name: '', email: '', password: '' })

// Edit
const showEditModal = ref(false)
const editTarget = ref<OrtuUser | null>(null)
const editForm = reactive({ full_name: '', email: '' })
const editing = ref(false)

// Reset sandi
const showResetModal = ref(false)
const resetTarget = ref<{ id: string; full_name: string } | null>(null)
const resetPassword = ref('')
const resetting = ref(false)

// Hapus
const showDeleteModal = ref(false)
const deleteTarget = ref<OrtuUser | null>(null)
const deleting = ref(false)

async function fetchOrtu() {
  loading.value = true
  const { data } = await supabase
    .from('users')
    .select(`
      id, full_name, email,
      parent_students(
        student_id,
        student:students(full_name, class:classes(name))
      )
    `)
    .eq('school_id', auth.profile!.school_id)
    .eq('role', 'ortu')

  ortuList.value = (data ?? []).map((u: any) => ({
    id: u.id,
    full_name: u.full_name,
    email: u.email ?? '—',
    children: (u.parent_students ?? []).map((ps: any) => ({
      student_id: ps.student_id,
      student_name: ps.student?.full_name ?? '—',
      class_name: ps.student?.class?.name ?? '—',
    })),
  }))
  loading.value = false
}

await fetchOrtu()

// --- Tambah ---
async function invite() {
  if (!addForm.full_name.trim() || !addForm.email.trim() || !addForm.password.trim()) return
  adding.value = true
  try {
    const { error } = await supabase.rpc('create_school_user', {
      p_email: addForm.email,
      p_password: addForm.password,
      p_full_name: addForm.full_name,
      p_role: 'ortu',
    })
    if (error) throw error
    push(`Akun ${addForm.full_name} berhasil dibuat.`, 'accent')
    showAddModal.value = false
    addForm.full_name = ''
    addForm.email = ''
    addForm.password = ''
    await fetchOrtu()
  } catch (e: any) {
    push(e.message ?? 'Gagal membuat akun.', 'ink')
  } finally {
    adding.value = false
  }
}

// --- Edit ---
function openEdit(ortu: OrtuUser) {
  editTarget.value = ortu
  editForm.full_name = ortu.full_name
  editForm.email = ortu.email
  showEditModal.value = true
}

async function saveEdit() {
  if (!editForm.full_name.trim() || !editForm.email.trim()) return
  editing.value = true
  try {
    const { error } = await supabase.rpc('update_school_user', {
      p_user_id: editTarget.value!.id,
      p_full_name: editForm.full_name,
      p_email: editForm.email,
    })
    if (error) throw error
    push('Data orang tua diperbarui.', 'accent')
    showEditModal.value = false
    await fetchOrtu()
  } catch (e: any) {
    push(e.message ?? 'Gagal memperbarui data.', 'ink')
  } finally {
    editing.value = false
  }
}

// --- Reset sandi ---
function openReset(ortu: OrtuUser) {
  resetTarget.value = { id: ortu.id, full_name: ortu.full_name }
  resetPassword.value = ''
  showResetModal.value = true
}

async function doReset() {
  if (resetPassword.value.length < 8) {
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
  } catch (e: any) {
    push(e.message ?? 'Gagal reset kata sandi.', 'ink')
  } finally {
    resetting.value = false
  }
}

// --- Hapus ---
function openDelete(ortu: OrtuUser) {
  deleteTarget.value = ortu
  showDeleteModal.value = true
}

async function doDelete() {
  deleting.value = true
  try {
    const { error } = await supabase.rpc('delete_school_user', {
      p_user_id: deleteTarget.value!.id,
    })
    if (error) throw error
    push(`Akun ${deleteTarget.value!.full_name} dihapus.`, 'accent')
    showDeleteModal.value = false
    await fetchOrtu()
  } catch (e: any) {
    push(e.message ?? 'Gagal menghapus akun.', 'ink')
  } finally {
    deleting.value = false
  }
}

async function removeChild(ortuId: string, studentId: string) {
  if (!confirm('Lepas hubungan orang tua - anak ini?')) return
  const { error } = await supabase
    .from('parent_students')
    .delete()
    .eq('user_id', ortuId)
    .eq('student_id', studentId)
  if (error) { push('Gagal melepas hubungan.', 'ink'); return }
  push('Hubungan dilepas.', 'accent')
  await fetchOrtu()
}
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="MANAJEMEN"
      title="Orang Tua"
      subtitle="Daftar orang tua terdaftar dan anak yang mereka pantau."
    >
      <template #actions>
        <UiBtn icon="plus" @click="showAddModal = true">Undang Orang Tua</UiBtn>
      </template>
    </UiPageHeader>

    <div v-if="loading" class="text-sm text-mute py-8">Memuat…</div>

    <UiEmpty
      v-else-if="!ortuList.length"
      icon="users"
      title="Belum ada orang tua terdaftar"
      hint="Undang orang tua agar mereka bisa memantau tabungan anak."
    >
      <UiBtn icon="plus" @click="showAddModal = true">Undang Orang Tua</UiBtn>
    </UiEmpty>

    <div v-else class="space-y-3">
      <UiCard v-for="ortu in ortuList" :key="ortu.id">
        <div class="flex flex-col md:flex-row md:items-start gap-4 mb-4">
          <!-- Info ortu -->
          <div class="flex items-center gap-3 min-w-[220px]">
            <UiAvatar :name="ortu.full_name" :size="44" />
            <div class="flex-1 min-w-0">
              <p class="font-medium text-ink truncate">{{ ortu.full_name }}</p>
              <p class="text-xs text-mute truncate">{{ ortu.email }}</p>
            </div>
          </div>

          <!-- Daftar anak -->
          <div class="flex-1">
            <p class="text-eyebrow text-mute uppercase tracking-widest mb-2">Anak yang dipantau</p>
            <div v-if="!ortu.children.length" class="text-xs text-mute italic">
              Belum ada anak — gunakan tombol "Hubungkan" di halaman siswa.
            </div>
            <div v-else class="flex flex-wrap gap-2">
              <div
                v-for="child in ortu.children"
                :key="child.student_id"
                class="flex items-center gap-1.5 pl-3 pr-2 py-1.5 bg-paper-2 border border-rule rounded-md text-sm"
              >
                <span class="font-medium text-ink">{{ child.student_name }}</span>
                <UiBadge variant="mute">{{ child.class_name }}</UiBadge>
                <button
                  @click="removeChild(ortu.id, child.student_id)"
                  class="ml-1 text-mute hover:text-accent transition-colors"
                  title="Lepas hubungan"
                >
                  <UiIcon name="x" :size="13" />
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Actions -->
        <div class="flex items-center gap-1 pt-3 border-t border-rule -mx-5 px-5">
          <button
            @click="openEdit(ortu)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-ink rounded transition-colors"
          >
            <UiIcon name="edit" :size="13" />
            Edit
          </button>
          <button
            @click="openReset(ortu)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-ink rounded transition-colors"
          >
            <UiIcon name="key" :size="13" />
            Reset Sandi
          </button>
          <button
            @click="openDelete(ortu)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-accent rounded transition-colors ml-auto"
          >
            <UiIcon name="trash" :size="13" />
            Hapus
          </button>
        </div>
      </UiCard>
    </div>

    <!-- Modal Tambah -->
    <UiModal :open="showAddModal" title="Undang Orang Tua" @close="showAddModal = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="addForm.full_name" placeholder="Nama orang tua / wali" />
        </UiField>
        <UiField label="Email" required>
          <UiInput v-model="addForm.email" type="email" icon="user" placeholder="email@orang-tua.com" />
        </UiField>
        <UiField label="Kata Sandi Awal" required hint="Beritahu orang tua kata sandi ini.">
          <UiInput v-model="addForm.password" type="text" icon="key" placeholder="min. 8 karakter" />
        </UiField>
        <UiAlert tone="info">
          Akun langsung aktif. Setelah terdaftar, hubungkan ke siswa melalui halaman <strong>Kelas → Siswa</strong>.
        </UiAlert>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showAddModal = false">Batal</UiBtn>
        <UiBtn @click="invite" :loading="adding" :disabled="adding">Buat Akun</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Edit -->
    <UiModal :open="showEditModal" title="Ubah Data Orang Tua" @close="showEditModal = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="editForm.full_name" placeholder="Nama orang tua / wali" />
        </UiField>
        <UiField label="Email" required hint="Email baru akan digunakan untuk login berikutnya.">
          <UiInput v-model="editForm.email" type="email" icon="user" placeholder="email@orang-tua.com" />
        </UiField>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showEditModal = false">Batal</UiBtn>
        <UiBtn @click="saveEdit" :loading="editing" :disabled="editing">Simpan Perubahan</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Reset Sandi -->
    <UiModal :open="showResetModal" title="Reset Kata Sandi" size="sm" @close="showResetModal = false">
      <p class="text-sm text-mute mb-4">
        Atur kata sandi baru untuk <strong class="text-ink">{{ resetTarget?.full_name }}</strong>.
        Beritahu orang tua kata sandi baru ini setelah direset.
      </p>
      <UiField label="Kata Sandi Baru" required>
        <UiInput v-model="resetPassword" type="text" icon="key" placeholder="min. 8 karakter" :disabled="resetting" />
      </UiField>
      <template #footer>
        <UiBtn variant="ghost" @click="showResetModal = false">Batal</UiBtn>
        <UiBtn @click="doReset" :loading="resetting" :disabled="resetting">Reset Sandi</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Hapus -->
    <UiModal :open="showDeleteModal" title="Hapus Akun Orang Tua" size="sm" @close="showDeleteModal = false">
      <p class="text-sm text-mute mb-3">
        Hapus akun <strong class="text-ink">{{ deleteTarget?.full_name }}</strong>?
        Tindakan ini tidak dapat dibatalkan.
      </p>
      <UiAlert tone="warn">
        Semua hubungan dengan siswa akan ikut dihapus.
      </UiAlert>
      <template #footer>
        <UiBtn variant="ghost" @click="showDeleteModal = false">Batal</UiBtn>
        <UiBtn variant="danger" @click="doDelete" :loading="deleting" :disabled="deleting">Ya, Hapus</UiBtn>
      </template>
    </UiModal>
  </div>
</template>
