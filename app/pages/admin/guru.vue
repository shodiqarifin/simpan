<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const { push } = useToast()

const teachers = ref<any[]>([])
const classes = ref<{ id: string; name: string }[]>([])
const loading = ref(true)

// Add
const showAddModal = ref(false)
const addForm = reactive({ full_name: '', email: '', password: '', class_id: '' })
const adding = ref(false)

// Edit
const showEditModal = ref(false)
const editTarget = ref<any>(null)
const editForm = reactive({ full_name: '', email: '' })
const editing = ref(false)

// Reset sandi
const showResetModal = ref(false)
const resetTarget = ref<{ id: string; full_name: string } | null>(null)
const resetPassword = ref('')
const resetting = ref(false)

// Hapus
const showDeleteModal = ref(false)
const deleteTarget = ref<any>(null)
const deleting = ref(false)

async function fetchTeachers() {
  loading.value = true
  const { data } = await supabase
    .from('users')
    .select('*, teacher_classes(class:classes(name))')
    .eq('school_id', auth.profile!.school_id)
    .eq('role', 'guru')
  teachers.value = (data ?? []).map((u: any) => ({
    ...u,
    classes: u.teacher_classes?.map((tc: any) => tc.class?.name).filter(Boolean) ?? [],
  }))
  loading.value = false
}

async function fetchClasses() {
  const { data } = await supabase
    .from('classes')
    .select('id, name')
    .eq('school_id', auth.profile!.school_id)
    .order('grade')
  classes.value = data ?? []
}

await Promise.all([fetchTeachers(), fetchClasses()])

// --- Add ---
async function add() {
  if (!addForm.full_name.trim() || !addForm.email.trim() || !addForm.password.trim()) return
  adding.value = true
  try {
    const { data: userId, error } = await supabase.rpc('create_school_user', {
      p_email: addForm.email,
      p_password: addForm.password,
      p_full_name: addForm.full_name,
      p_role: 'guru',
    })
    if (error) throw error
    if (addForm.class_id && userId) {
      await supabase.from('teacher_classes').insert({ user_id: userId, class_id: addForm.class_id })
    }
    push(`Akun ${addForm.full_name} berhasil dibuat.`, 'accent')
    showAddModal.value = false
    addForm.full_name = ''
    addForm.email = ''
    addForm.password = ''
    addForm.class_id = ''
    await fetchTeachers()
  } catch (e: any) {
    push(e.message ?? 'Gagal membuat akun.', 'ink')
  } finally {
    adding.value = false
  }
}

// --- Edit ---
function openEdit(t: any) {
  editTarget.value = t
  editForm.full_name = t.full_name
  editForm.email = t.email ?? ''
  showEditModal.value = true
}

async function saveEdit() {
  if (!editForm.full_name.trim() || !editForm.email.trim()) return
  editing.value = true
  try {
    const { error } = await supabase.rpc('update_school_user', {
      p_user_id: editTarget.value.id,
      p_full_name: editForm.full_name,
      p_email: editForm.email,
    })
    if (error) throw error
    push('Data guru diperbarui.', 'accent')
    showEditModal.value = false
    await fetchTeachers()
  } catch (e: any) {
    push(e.message ?? 'Gagal memperbarui data.', 'ink')
  } finally {
    editing.value = false
  }
}

// --- Reset sandi ---
function openReset(t: any) {
  resetTarget.value = { id: t.id, full_name: t.full_name }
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
function openDelete(t: any) {
  deleteTarget.value = t
  showDeleteModal.value = true
}

async function doDelete() {
  deleting.value = true
  try {
    const { error } = await supabase.rpc('delete_school_user', {
      p_user_id: deleteTarget.value.id,
    })
    if (error) throw error
    push(`Akun ${deleteTarget.value.full_name} dihapus.`, 'accent')
    showDeleteModal.value = false
    await fetchTeachers()
  } catch (e: any) {
    push(e.message ?? 'Gagal menghapus akun.', 'ink')
  } finally {
    deleting.value = false
  }
}
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="MANAJEMEN"
      title="Guru & Wali Kelas"
      subtitle="Daftar guru terdaftar beserta kelas yang dipegang."
    >
      <template #actions>
        <UiBtn icon="plus" @click="showAddModal = true">Tambah Guru</UiBtn>
      </template>
    </UiPageHeader>

    <div v-if="loading" class="text-sm text-mute py-8">Memuat…</div>

    <UiEmpty v-else-if="!teachers.length" icon="users" title="Belum ada guru" hint="Tambahkan guru untuk mulai mengelola kelas.">
      <UiBtn icon="plus" @click="showAddModal = true">Tambah Guru</UiBtn>
    </UiEmpty>

    <div v-else class="grid gap-3" style="grid-template-columns: repeat(auto-fill, minmax(min(100%, 280px), 1fr))">
      <UiCard v-for="t in teachers" :key="t.id" class="flex flex-col gap-0">
        <!-- Info -->
        <div class="flex items-center gap-3 mb-3">
          <UiAvatar :name="t.full_name" :size="44" />
          <div class="flex-1 min-w-0">
            <p class="font-medium text-ink truncate">{{ t.full_name }}</p>
            <p class="text-xs text-mute truncate">{{ t.email }}</p>
          </div>
        </div>

        <!-- Kelas -->
        <div class="mb-4">
          <p class="text-eyebrow text-mute uppercase tracking-widest mb-2">Wali Kelas</p>
          <div v-if="t.classes.length" class="flex flex-wrap gap-1.5">
            <UiBadge v-for="c in t.classes" :key="c">{{ c }}</UiBadge>
          </div>
          <p v-else class="text-xs text-mute">Belum ada kelas</p>
        </div>

        <!-- Actions -->
        <div class="flex items-center gap-1 pt-3 border-t border-rule -mx-5 px-5">
          <button
            @click="openEdit(t)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-ink rounded transition-colors"
          >
            <UiIcon name="edit" :size="13" />
            Edit
          </button>
          <button
            @click="openReset(t)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-ink rounded transition-colors"
          >
            <UiIcon name="key" :size="13" />
            Reset Sandi
          </button>
          <button
            @click="openDelete(t)"
            class="flex items-center gap-1.5 px-2.5 py-1.5 text-xs font-medium text-mute hover:text-accent rounded transition-colors ml-auto"
          >
            <UiIcon name="trash" :size="13" />
            Hapus
          </button>
        </div>
      </UiCard>
    </div>

    <!-- Modal Tambah -->
    <UiModal :open="showAddModal" title="Tambah Guru Baru" @close="showAddModal = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="addForm.full_name" placeholder="Nama lengkap guru" />
        </UiField>
        <UiField label="Email" required>
          <UiInput v-model="addForm.email" type="email" placeholder="guru@sekolah.sch.id" icon="user" />
        </UiField>
        <UiField label="Kata Sandi Awal" required hint="Beritahu guru kata sandi ini.">
          <UiInput v-model="addForm.password" type="text" icon="key" placeholder="min. 8 karakter" />
        </UiField>
        <UiField label="Assign ke Kelas" hint="Opsional — bisa diubah kapan saja dari halaman Kelas.">
          <UiSelect v-model="addForm.class_id">
            <option value="">— belum ditentukan —</option>
            <option v-for="c in classes" :key="c.id" :value="c.id">{{ c.name }}</option>
          </UiSelect>
        </UiField>
        <UiAlert tone="info">
          Akun langsung aktif. Beritahu guru email dan kata sandi ini.
        </UiAlert>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showAddModal = false">Batal</UiBtn>
        <UiBtn @click="add" :loading="adding" :disabled="adding">Buat Akun</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Edit -->
    <UiModal :open="showEditModal" title="Ubah Data Guru" @close="showEditModal = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="editForm.full_name" placeholder="Nama lengkap guru" />
        </UiField>
        <UiField label="Email" required hint="Email baru akan digunakan untuk login berikutnya.">
          <UiInput v-model="editForm.email" type="email" icon="user" placeholder="guru@sekolah.sch.id" />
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
        Beritahu guru kata sandi baru ini setelah direset.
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
    <UiModal :open="showDeleteModal" title="Hapus Akun Guru" size="sm" @close="showDeleteModal = false">
      <p class="text-sm text-mute mb-2">
        Hapus akun <strong class="text-ink">{{ deleteTarget?.full_name }}</strong>?
        Tindakan ini tidak dapat dibatalkan.
      </p>
      <UiAlert tone="warn">
        Guru yang sudah mencatat transaksi tidak dapat dihapus untuk menjaga audit trail.
      </UiAlert>
      <template #footer>
        <UiBtn variant="ghost" @click="showDeleteModal = false">Batal</UiBtn>
        <UiBtn variant="danger" @click="doDelete" :loading="deleting" :disabled="deleting">Ya, Hapus</UiBtn>
      </template>
    </UiModal>
  </div>
</template>
