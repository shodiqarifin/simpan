<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const classId = computed(() => route.params.id as string)

const supabase = useSupabaseClient()
const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const { push } = useToast()

await Promise.all([
  classesStore.fetchAll(),
  studentsStore.fetchByClass(classId.value),
])

const cls = computed(() => classesStore.byId(classId.value))
const otherClasses = computed(() => classesStore.items.filter(c => c.id !== classId.value))

// Satu target kelas default untuk bulk set
const bulkTarget = ref('')

// Map: student_id → target class_id (kosong = tinggal kelas / tetap di kelas ini)
const assignments = ref<Record<string, string>>(
  Object.fromEntries(studentsStore.items.map(s => [s.id, '']))
)

// Tambahkan siswa baru yang masuk ke store setelah page load
watch(() => studentsStore.items, (students) => {
  for (const s of students) {
    if (!(s.id in assignments.value)) assignments.value[s.id] = ''
  }
}, { deep: true })

// Kalau bulk target berubah, apply ke semua yang belum di-override manual
function applyBulk() {
  if (!bulkTarget.value) return
  for (const id in assignments.value) {
    assignments.value[id] = bulkTarget.value
  }
}

const naik = computed(() => Object.values(assignments.value).filter(v => v && v !== classId.value).length)
const tinggal = computed(() => Object.values(assignments.value).filter(v => !v || v === classId.value).length)

const saving = ref(false)
const confirmed = ref(false)

function showConfirm() {
  if (naik.value === 0) {
    push('Belum ada siswa yang dipindahkan.', 'ink')
    return
  }
  confirmed.value = true
}

async function execute() {
  saving.value = true
  try {
    // Kelompokkan siswa per kelas tujuan
    const groups: Record<string, string[]> = {}
    for (const [studentId, targetClassId] of Object.entries(assignments.value)) {
      if (targetClassId && targetClassId !== classId.value) {
        if (!groups[targetClassId]) groups[targetClassId] = []
        groups[targetClassId].push(studentId)
      }
    }

    // Batch update per kelas tujuan
    for (const [targetClassId, studentIds] of Object.entries(groups)) {
      const { error } = await supabase.from('students').update({ class_id: targetClassId }).in('id', studentIds)
      if (error) throw error
    }

    push(`${naik.value} siswa berhasil dipindahkan.`, 'accent')
    confirmed.value = false
    await navigateTo('/admin/kelas')
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    saving.value = false
  }
}

function targetLabel(studentId: string) {
  const targetId = assignments.value[studentId]
  if (!targetId) return null
  return classesStore.items.find(c => c.id === targetId)?.name ?? null
}
</script>

<template>
  <div>
    <UiBackLink to="/admin/kelas" label="Semua Kelas" />
    <UiPageHeader
      eyebrow="MANAJEMEN · PINDAH KELAS"
      :title="cls?.name ?? '…'"
      :subtitle="`${studentsStore.items.length} siswa — tentukan kelas tujuan masing-masing`"
    />

    <!-- Bulk Assign -->
    <UiCard class="mb-5">
      <p class="text-eyebrow text-mute uppercase tracking-widest mb-3">Set Semua Sekaligus</p>
      <div class="flex flex-wrap gap-3 items-end">
        <UiField label="Pindahkan semua ke" class="flex-1 min-w-48">
          <UiSelect v-model="bulkTarget" placeholder="— pilih kelas tujuan —">
            <option value="">— pilih kelas tujuan —</option>
            <option v-for="c in otherClasses" :key="c.id" :value="c.id">{{ c.name }}</option>
          </UiSelect>
        </UiField>
        <UiBtn variant="ghost" @click="applyBulk" :disabled="!bulkTarget">Terapkan ke Semua</UiBtn>
      </div>
      <p class="text-xs text-mute mt-2">
        Setelah diterapkan, kamu masih bisa mengubah kelas tujuan per siswa di bawah.
      </p>
    </UiCard>

    <!-- Summary chips -->
    <div class="flex flex-wrap gap-3 mb-4">
      <div class="flex items-center gap-2 px-3 py-2 bg-accent-soft border border-accent/20 rounded-md text-sm">
        <span class="font-mono font-semibold text-accent">{{ naik }}</span>
        <span class="text-accent">siswa akan dipindahkan</span>
      </div>
      <div class="flex items-center gap-2 px-3 py-2 bg-paper-2 border border-rule rounded-md text-sm">
        <span class="font-mono font-semibold text-ink">{{ tinggal }}</span>
        <span class="text-mute">siswa tidak dipindahkan</span>
      </div>
    </div>

    <!-- Tabel per siswa -->
    <UiEmpty
      v-if="!studentsStore.items.length"
      icon="users"
      title="Tidak ada siswa di kelas ini"
    />

    <div v-else class="bg-surface border border-rule rounded-lg shadow-sm overflow-x-auto mb-6">
      <table class="w-full text-sm min-w-[480px]">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold w-10 hidden sm:table-cell" />
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Siswa</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">NIS</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Kelas Tujuan</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden sm:table-cell">Status</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="s in studentsStore.items"
            :key="s.id"
            :class="[
              'border-b border-rule last:border-0 transition-colors',
              assignments[s.id] ? 'bg-accent-soft/30' : 'hover:bg-paper-2/40',
            ]"
          >
            <td class="px-4 py-3 hidden sm:table-cell">
              <UiAvatar :name="s.full_name" :size="32" />
            </td>
            <td class="px-4 py-3 font-medium text-ink">{{ s.full_name }}</td>
            <td class="px-4 py-3 font-mono text-mute text-xs hidden md:table-cell">{{ s.nis }}</td>
            <td class="px-4 py-3 min-w-[160px]">
              <UiSelect v-model="assignments[s.id]" :aria-label="`Kelas tujuan untuk ${s.full_name}`">
                <option value="">— tinggal kelas —</option>
                <option v-for="c in otherClasses" :key="c.id" :value="c.id">{{ c.name }}</option>
              </UiSelect>
            </td>
            <td class="px-4 py-3 hidden sm:table-cell">
              <span v-if="assignments[s.id]" class="inline-flex items-center gap-1.5 text-xs font-medium text-accent">
                <UiIcon name="arrow-right" :size="12" />
                {{ targetLabel(s.id) }}
              </span>
              <span v-else class="text-xs text-mute italic">Tinggal kelas</span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Action -->
    <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 p-4 bg-surface border border-rule rounded-lg">
      <p class="text-sm text-mute">
        <strong class="text-ink">{{ naik }}</strong> siswa akan dipindahkan ·
        <strong class="text-ink">{{ tinggal }}</strong> siswa tidak dipindahkan
      </p>
      <div class="flex gap-2 flex-shrink-0">
        <UiBtn variant="ghost" @click="navigateTo('/admin/kelas')">Batal</UiBtn>
        <UiBtn @click="showConfirm" :disabled="naik === 0">Proses Pindah Kelas</UiBtn>
      </div>
    </div>

    <!-- Confirm Modal -->
    <UiModal :open="confirmed" title="Konfirmasi Pindah Kelas" size="sm" @close="confirmed = false">
      <div class="space-y-3 mb-4">
        <p class="text-sm text-mute">Perubahan berikut akan diterapkan:</p>
        <div class="space-y-1.5 max-h-48 overflow-y-auto">
          <div
            v-for="s in studentsStore.items.filter(s => assignments[s.id])"
            :key="s.id"
            class="flex items-center justify-between text-sm py-1.5 border-b border-rule last:border-0"
          >
            <span class="font-medium text-ink">{{ s.full_name }}</span>
            <span class="flex items-center gap-1.5 text-mute text-xs">
              <span>{{ cls?.name }}</span>
              <UiIcon name="arrow-right" :size="11" />
              <span class="text-accent font-medium">{{ targetLabel(s.id) }}</span>
            </span>
          </div>
        </div>
        <div v-if="tinggal > 0" class="text-xs text-mute bg-paper-2 rounded-md px-3 py-2">
          {{ tinggal }} siswa tetap di {{ cls?.name }} (tinggal kelas).
        </div>
      </div>
      <UiAlert tone="warn">
        Tindakan ini tidak dapat dibatalkan otomatis. Pastikan data sudah benar.
      </UiAlert>
      <template #footer>
        <UiBtn variant="ghost" @click="confirmed = false">Batal</UiBtn>
        <UiBtn @click="execute" :loading="saving" :disabled="saving">
          {{ saving ? 'Memproses…' : 'Ya, Pindahkan' }}
        </UiBtn>
      </template>
    </UiModal>
  </div>
</template>
