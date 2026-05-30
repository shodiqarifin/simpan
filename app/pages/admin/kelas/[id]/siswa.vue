<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const classId = computed(() => route.params.id as string)
const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const { push } = useToast()
const { fmtRupiah } = useFormat()
const { downloadCSV } = useExport()

await Promise.all([classesStore.fetchAll(), studentsStore.fetchByClass(classId.value)])
const cls = computed(() => classesStore.byId(classId.value))

const supabase = useSupabaseClient()
const auth = useAuthStore()

const search = ref('')
const showModal = ref(false)
const editing = ref<any>(null)
const saving = ref(false)
const revealedCodes = ref<Record<string, boolean>>({})
const form = reactive({ full_name: '', nis: '' })

// Parent assignment
const showOrtuModal = ref(false)
const assigningStudent = ref<any>(null)
const ortuList = ref<any[]>([])
const assignedMap = ref<Record<string, any[]>>({})
const ortuSaving = ref(false)
const ortuSearch = ref('')

const filteredOrtu = computed(() => {
  const q = ortuSearch.value.toLowerCase()
  return q ? ortuList.value.filter(o => o.full_name.toLowerCase().includes(q)) : ortuList.value
})

async function fetchAssignedParents() {
  const studentIds = studentsStore.items.map(s => s.id)
  if (!studentIds.length) return
  const { data } = await supabase
    .from('parent_students')
    .select('user_id, student_id, ortu:users(full_name)')
    .in('student_id', studentIds)
  const map: Record<string, any[]> = {}
  ;(data ?? []).forEach((ps: any) => {
    if (!map[ps.student_id]) map[ps.student_id] = []
    map[ps.student_id]!.push({ user_id: ps.user_id, full_name: ps.ortu?.full_name ?? '—' })
  })
  assignedMap.value = map
}

async function fetchOrtuList() {
  const { data } = await supabase
    .from('users')
    .select('id, full_name')
    .eq('school_id', auth.profile!.school_id)
    .eq('role', 'ortu')
  ortuList.value = data ?? []
}

await fetchAssignedParents()

async function openOrtuModal(student: any) {
  assigningStudent.value = student
  ortuSearch.value = ''
  await fetchOrtuList()
  showOrtuModal.value = true
}

function isAssigned(ortuId: string) {
  return (assignedMap.value[assigningStudent.value?.id] ?? []).some(p => p.user_id === ortuId)
}

async function toggleOrtu(ortu: any) {
  if (!assigningStudent.value) return
  ortuSaving.value = true
  const studentId = assigningStudent.value.id
  try {
    if (isAssigned(ortu.id)) {
      await supabase.from('parent_students')
        .delete()
        .eq('user_id', ortu.id)
        .eq('student_id', studentId)
      assignedMap.value[studentId] = (assignedMap.value[studentId] ?? []).filter(p => p.user_id !== ortu.id)
      push(`${ortu.full_name} dilepas dari ${assigningStudent.value.full_name}.`, 'ink')
    } else {
      await supabase.from('parent_students').insert({ user_id: ortu.id, student_id: studentId })
      if (!assignedMap.value[studentId]) assignedMap.value[studentId] = []
      assignedMap.value[studentId].push({ user_id: ortu.id, full_name: ortu.full_name })
      push(`${ortu.full_name} dihubungkan ke ${assigningStudent.value.full_name}.`, 'accent')
    }
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    ortuSaving.value = false
  }
}

const filtered = computed(() => {
  const q = search.value.toLowerCase()
  return studentsStore.items.filter(s =>
    s.full_name.toLowerCase().includes(q) ||
    s.nis.includes(q) ||
    s.access_code.toLowerCase().includes(q)
  )
})

function openAdd() {
  editing.value = null
  form.full_name = ''
  form.nis = ''
  showModal.value = true
}

function openEdit(s: any) {
  editing.value = s
  form.full_name = s.full_name
  form.nis = s.nis
  showModal.value = true
}

async function save() {
  if (!form.full_name.trim() || !form.nis.trim()) return
  saving.value = true
  try {
    if (editing.value) {
      await studentsStore.update(editing.value.id, { full_name: form.full_name, nis: form.nis })
      push('Data siswa diperbarui.', 'accent')
    } else {
      await studentsStore.create({ full_name: form.full_name, nis: form.nis, class_id: classId.value })
      push(`${form.full_name} ditambahkan.`, 'accent')
    }
    showModal.value = false
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    saving.value = false
  }
}

async function copyCode(student: any) {
  await navigator.clipboard.writeText(student.access_code)
  push(`Kode ${student.access_code} disalin.`, 'accent')
}

async function regenerate(student: any) {
  if (!confirm(`Reset kode akses ${student.full_name}? Kode lama tidak bisa dipakai lagi.`)) return
  try {
    const newCode = await studentsStore.regenerateCode(student.id)
    push(`Kode baru: ${newCode}`, 'accent')
  } catch (e: any) {
    push(e.message ?? 'Gagal regenerasi kode.', 'ink')
  }
}

function printCodes() {
  const rows = [
    ['NIS', 'Nama Siswa', 'Kode Akses Orang Tua'],
    ...studentsStore.items.map(s => [s.nis, s.full_name, s.access_code])
  ]
  downloadCSV(`kode-akses-${cls.value?.name ?? 'kelas'}.csv`, rows)
}
</script>

<template>
  <div>
    <UiBackLink to="/admin/kelas" label="Semua Kelas" />
    <UiPageHeader
      eyebrow="MANAJEMEN · KELAS"
      :title="cls?.name ?? '…'"
      :subtitle="`${studentsStore.items.length} siswa terdaftar`"
    >
      <template #actions>
        <UiBtn variant="ghost" icon="download" @click="printCodes">Cetak Kode</UiBtn>
        <UiBtn icon="plus" @click="openAdd">Tambah Siswa</UiBtn>
      </template>
    </UiPageHeader>

    <!-- Search -->
    <div class="mb-4">
      <UiInput v-model="search" icon="search" placeholder="Cari nama, NIS, atau kode akses…" aria-label="Cari siswa" />
    </div>

    <UiEmpty v-if="!filtered.length" icon="users" title="Tidak ada siswa" :hint="search ? 'Coba kata kunci lain.' : 'Tambahkan siswa ke kelas ini.'" />

    <div v-else class="bg-surface border border-rule rounded-lg shadow-sm overflow-x-auto">
      <table class="w-full text-sm min-w-[480px]">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold w-10 hidden sm:table-cell" />
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Nama Siswa</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">NIS</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Kode Akses</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden lg:table-cell">Orang Tua</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Saldo</th>
            <th class="px-4 py-3 w-10" />
          </tr>
        </thead>
        <tbody>
          <tr v-for="s in filtered" :key="s.id" class="border-b border-rule last:border-0 hover:bg-paper-2/50 transition-colors">
            <td class="px-4 py-3 hidden sm:table-cell">
              <UiAvatar :name="s.full_name" :size="32" />
            </td>
            <td class="px-4 py-3 font-medium text-ink">{{ s.full_name }}</td>
            <td class="px-4 py-3 font-mono text-mute hidden md:table-cell">{{ s.nis }}</td>
            <td class="px-4 py-3">
              <div class="flex items-center gap-1.5">
                <code class="font-mono text-xs tracking-widest bg-paper-2 px-2 py-0.5 rounded-sm">
                  {{ revealedCodes[s.id] ? s.access_code : '••••••' }}
                </code>
                <button @click="revealedCodes[s.id] = !revealedCodes[s.id]" class="text-mute hover:text-ink transition-colors">
                  <UiIcon :name="revealedCodes[s.id] ? 'eye-off' : 'eye'" :size="14" />
                </button>
                <button @click="copyCode(s)" class="text-mute hover:text-ink transition-colors">
                  <UiIcon name="copy" :size="14" />
                </button>
                <button @click="regenerate(s)" class="text-mute hover:text-ink transition-colors">
                  <UiIcon name="refresh" :size="14" />
                </button>
              </div>
            </td>
            <td class="px-4 py-3 hidden lg:table-cell">
              <div class="flex flex-wrap gap-1.5 items-center">
                <span
                  v-for="p in (assignedMap[s.id] ?? [])"
                  :key="p.user_id"
                  class="text-xs text-mute bg-paper-2 px-2 py-0.5 rounded-sm border border-rule"
                >{{ p.full_name }}</span>
                <button
                  @click="openOrtuModal(s)"
                  class="text-xs text-accent hover:underline transition-colors"
                >
                  {{ (assignedMap[s.id] ?? []).length ? '+ ubah' : '+ hubungkan' }}
                </button>
              </div>
            </td>
            <td class="px-4 py-3 text-right font-mono text-ink">{{ fmtRupiah(s.balance ?? 0) }}</td>
            <td class="px-4 py-3">
              <div class="flex items-center gap-2 justify-end">
                <button @click="openOrtuModal(s)" class="text-mute hover:text-ink transition-colors lg:hidden" title="Hubungkan orang tua">
                  <UiIcon name="users" :size="15" />
                </button>
                <button @click="openEdit(s)" class="text-mute hover:text-ink transition-colors">
                  <UiIcon name="edit" :size="15" />
                </button>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal Assign Orang Tua -->
    <UiModal :open="showOrtuModal" size="md" @close="showOrtuModal = false">
      <template #default>
        <div class="mb-4">
          <p class="text-eyebrow text-mute uppercase tracking-widest mb-1">Hubungkan Orang Tua</p>
          <h3 class="font-serif text-[22px] text-ink">{{ assigningStudent?.full_name }}</h3>
          <p class="text-xs text-mute mt-0.5">Centang orang tua yang bisa memantau tabungan siswa ini.</p>
        </div>

        <UiInput v-model="ortuSearch" icon="search" placeholder="Cari nama orang tua…" class="mb-3" aria-label="Cari orang tua" />

        <div v-if="!ortuList.length" class="py-6 text-center">
          <p class="text-sm text-mute">Belum ada orang tua terdaftar.</p>
          <NuxtLink to="/admin/ortu" class="text-sm text-accent hover:underline mt-1 inline-block">
            Undang orang tua di sini →
          </NuxtLink>
        </div>

        <div v-else class="space-y-1 max-h-64 overflow-y-auto">
          <button
            v-for="ortu in filteredOrtu"
            :key="ortu.id"
            @click="toggleOrtu(ortu)"
            :disabled="ortuSaving"
            :class="[
              'w-full flex items-center gap-3 px-3 py-2.5 rounded-md border transition-all text-left',
              isAssigned(ortu.id)
                ? 'border-accent bg-accent-soft text-accent'
                : 'border-rule text-ink hover:border-rule-strong hover:bg-paper-2',
            ]"
          >
            <UiAvatar :name="ortu.full_name" :size="32" />
            <span class="flex-1 text-sm font-medium">{{ ortu.full_name }}</span>
            <UiIcon :name="isAssigned(ortu.id) ? 'check' : 'plus'" :size="14" />
          </button>
          <p v-if="filteredOrtu.length === 0" class="text-sm text-mute text-center py-4">
            Tidak ada hasil.
          </p>
        </div>

        <div class="mt-4 pt-4 border-t border-rule flex justify-between items-center">
          <NuxtLink to="/admin/ortu" class="text-xs text-mute hover:text-ink transition-colors" @click="showOrtuModal = false">
            + Undang orang tua baru
          </NuxtLink>
          <UiBtn @click="showOrtuModal = false">Selesai</UiBtn>
        </div>
      </template>
    </UiModal>

    <UiModal :open="showModal" :title="editing ? 'Ubah Data Siswa' : 'Tambah Siswa Baru'" @close="showModal = false">
      <div class="space-y-4">
        <UiField label="Nama Lengkap" required>
          <UiInput v-model="form.full_name" placeholder="Nama lengkap siswa" />
        </UiField>
        <UiField label="NIS" required hint="Nomor Induk Siswa (7 digit)">
          <UiInput v-model="form.nis" placeholder="1234567" />
        </UiField>
        <UiAlert v-if="!editing" tone="info">
          Kode akses orang tua 6 karakter akan dibuat otomatis setelah siswa ditambahkan.
        </UiAlert>
      </div>
      <template #footer>
        <UiBtn variant="ghost" @click="showModal = false">Batal</UiBtn>
        <UiBtn @click="save" :loading="saving" :disabled="saving">
          {{ editing ? 'Simpan Perubahan' : 'Tambah Siswa' }}
        </UiBtn>
      </template>
    </UiModal>
  </div>
</template>
