<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const store = useClassesStore()
const { push } = useToast()

const teachers = ref<{ id: string; full_name: string }[]>([])

await Promise.all([
  store.fetchAll(),
  supabase
    .from('users')
    .select('id, full_name')
    .eq('school_id', auth.profile!.school_id)
    .eq('role', 'guru')
    .then(({ data }) => { teachers.value = data ?? [] }),
])

const showModal = ref(false)
const editing = ref<any>(null)
const saving = ref(false)
const form = reactive({ name: '', grade: 1, teacher_id: '' })

const showDeleteModal = ref(false)
const deleteTarget = ref<any>(null)
const deleting = ref(false)

function openDelete(cls: any) {
  deleteTarget.value = cls
  showDeleteModal.value = true
}

async function doDelete() {
  deleting.value = true
  try {
    await store.destroy(deleteTarget.value.id)
    push(`Kelas ${deleteTarget.value.name} dihapus.`, 'accent')
    showDeleteModal.value = false
  } catch (e: any) {
    push(e.message ?? 'Gagal menghapus kelas.', 'ink')
  } finally {
    deleting.value = false
  }
}

function openAdd() {
  editing.value = null
  form.name = ''
  form.grade = 1
  form.teacher_id = ''
  showModal.value = true
}

function openEdit(cls: any) {
  editing.value = cls
  form.name = cls.name
  form.grade = cls.grade
  form.teacher_id = cls.teacher_id ?? ''
  showModal.value = true
}

async function save() {
  if (!form.name.trim()) return
  saving.value = true
  try {
    const teacherId = form.teacher_id || null
    if (editing.value) {
      const oldTeacherId = editing.value.teacher_id as string | null
      await store.update(editing.value.id, { name: form.name, grade: form.grade, teacher_id: teacherId })
      // Cabut akses guru lama jika wali kelas berubah
      if (oldTeacherId && oldTeacherId !== teacherId) {
        await supabase.from('teacher_classes')
          .delete()
          .eq('user_id', oldTeacherId)
          .eq('class_id', editing.value.id)
      }
      // Pastikan guru baru punya akses
      if (teacherId) {
        await supabase.from('teacher_classes')
          .upsert({ user_id: teacherId, class_id: editing.value.id }, { onConflict: 'user_id,class_id' })
      }
      push(`Kelas ${form.name} diperbarui.`, 'accent')
    } else {
      const cls = await store.create({ name: form.name, grade: form.grade, teacher_id: teacherId })
      if (teacherId && cls?.id) {
        await supabase.from('teacher_classes')
          .upsert({ user_id: teacherId, class_id: cls.id }, { onConflict: 'user_id,class_id' })
      }
      push(`Kelas ${form.name} ditambahkan.`, 'accent')
    }
    showModal.value = false
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div>
    <UiPageHeader eyebrow="MANAJEMEN" title="Kelas" subtitle="Tambah, ubah, dan kelola kelas serta wali kelasnya.">
      <template #actions>
        <UiBtn icon="plus" @click="openAdd">Tambah Kelas</UiBtn>
      </template>
    </UiPageHeader>

    <UiEmpty v-if="!store.items.length" icon="school" title="Belum ada kelas" hint="Tambahkan kelas pertama untuk mulai mengelola tabungan.">
      <UiBtn icon="plus" @click="openAdd">Tambah Kelas</UiBtn>
    </UiEmpty>

    <div v-else class="bg-surface border border-rule rounded-lg shadow-sm overflow-x-auto">
      <table class="w-full text-sm min-w-[360px]">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Nama Kelas</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden sm:table-cell">Tingkat</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">Wali Kelas</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">Siswa</th>
            <th class="px-4 py-3" />
          </tr>
        </thead>
        <tbody>
          <tr v-for="cls in store.items" :key="cls.id" class="border-b border-rule last:border-0 hover:bg-paper-2/50 transition-colors">
            <td class="px-4 py-3 font-medium text-ink">
              <NuxtLink :to="`/admin/kelas/${cls.id}/siswa`" class="hover:text-accent transition-colors">
                {{ cls.name }}
              </NuxtLink>
            </td>
            <td class="px-4 py-3 text-mute hidden sm:table-cell">{{ cls.grade }}</td>
            <td class="px-4 py-3 text-mute hidden md:table-cell">{{ cls.teacher_name ?? '— belum di-assign' }}</td>
            <td class="px-4 py-3 text-right font-mono text-ink hidden md:table-cell">{{ cls.student_count ?? 0 }} siswa</td>
            <td class="px-4 py-3">
              <div class="flex items-center gap-2 justify-end">
                <NuxtLink
                  :to="`/admin/kelas/${cls.id}/pindah-kelas`"
                  class="text-xs text-mute border border-rule-strong px-2 py-1 rounded-sm hover:text-ink hover:border-ink transition-colors hidden sm:inline-flex"
                >
                  Pindah Kelas
                </NuxtLink>
                <button @click="openEdit(cls)" class="text-mute hover:text-ink transition-colors">
                  <UiIcon name="edit" :size="15" />
                </button>
                <button @click="openDelete(cls)" class="text-mute hover:text-accent transition-colors">
                  <UiIcon name="trash" :size="15" />
                </button>
                <NuxtLink :to="`/admin/kelas/${cls.id}/siswa`" class="text-mute hover:text-ink transition-colors">
                  <UiIcon name="chevron-right" :size="15" />
                </NuxtLink>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal Hapus -->
    <UiModal :open="showDeleteModal" title="Hapus Kelas" size="sm" @close="showDeleteModal = false">
      <p class="text-sm text-mute mb-3">
        Hapus <strong class="text-ink">{{ deleteTarget?.name }}</strong>?
      </p>
      <UiAlert v-if="deleteTarget?.student_count > 0" tone="warn">
        Kelas ini memiliki {{ deleteTarget?.student_count }} siswa. Siswa tidak akan dihapus, tetapi tidak lagi memiliki kelas.
      </UiAlert>
      <UiAlert v-else tone="info">
        Kelas kosong. Tidak ada siswa yang terpengaruh.
      </UiAlert>
      <template #footer>
        <UiBtn variant="ghost" @click="showDeleteModal = false">Batal</UiBtn>
        <UiBtn variant="danger" @click="doDelete" :loading="deleting" :disabled="deleting">Ya, Hapus</UiBtn>
      </template>
    </UiModal>

    <!-- Modal Tambah/Edit -->
    <UiModal :open="showModal" :title="editing ? 'Ubah Kelas' : 'Tambah Kelas Baru'" @close="showModal = false">
      <div class="space-y-4">
        <UiField label="Nama Kelas" required>
          <UiInput v-model="form.name" placeholder="Contoh: Kelas 5A" />
        </UiField>
        <UiField label="Tingkat">
          <UiSelect v-model="form.grade">
            <option v-for="n in 6" :key="n" :value="n">{{ n }}</option>
          </UiSelect>
        </UiField>
        <UiField label="Wali Kelas" hint="Guru yang di-assign sebagai wali kelas otomatis mendapat akses ke kelas ini.">
          <UiSelect v-model="form.teacher_id" placeholder="— belum ditentukan —">
            <option value="">— belum ditentukan —</option>
            <option v-for="t in teachers" :key="t.id" :value="t.id">{{ t.full_name }}</option>
          </UiSelect>
        </UiField>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showModal = false">Batal</UiBtn>
        <UiBtn @click="save" :loading="saving" :disabled="saving">
          {{ editing ? 'Simpan Perubahan' : 'Tambah Kelas' }}
        </UiBtn>
      </template>
    </UiModal>
  </div>
</template>
