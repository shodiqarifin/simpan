<script setup lang="ts">
definePageMeta({ layout: 'default' })

const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const { fmtRupiah, fmtRelative } = useFormat()
const { downloadCSV } = useExport()

await Promise.all([classesStore.fetchAll(), studentsStore.fetchAll()])

const activeClass = ref<string>('all')

const filtered = computed(() => {
  if (activeClass.value === 'all') return studentsStore.items
  return studentsStore.items.filter(s => s.class_id === activeClass.value)
})

const ranked = computed(() => [...filtered.value].sort((a, b) => (b.balance ?? 0) - (a.balance ?? 0)))
const totalBalance = computed(() => filtered.value.reduce((s, st) => s + (st.balance ?? 0), 0))
const countByClass = computed(() => {
  const map: Record<string, number> = {}
  for (const s of studentsStore.items) map[s.class_id] = (map[s.class_id] ?? 0) + 1
  return map
})

function exportData() {
  const rows = [
    ['Nama Siswa', 'NIS', 'Kelas', 'Saldo'],
    ...ranked.value.map(s => [s.full_name, s.nis, classMap.value[s.class_id] ?? '', s.balance ?? 0]),
  ]
  downloadCSV('rekap-tabungan-sekolah.csv', rows)
}

const classMap = computed(() => Object.fromEntries(classesStore.items.map(c => [c.id, c.name])))
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="AUDIT & LAPORAN"
      title="Rekap Tabungan"
      subtitle="Rekap saldo seluruh siswa di semua kelas."
    >
      <template #actions>
        <UiBtn icon="download" @click="exportData">Export ke CSV</UiBtn>
      </template>
    </UiPageHeader>

    <!-- Filter Pills -->
    <div class="flex flex-wrap gap-2 mb-5">
      <button
        @click="activeClass = 'all'"
        :class="['px-3 py-1.5 rounded-full text-sm font-medium transition-colors border', activeClass === 'all' ? 'bg-ink text-paper border-ink' : 'border-rule-strong text-mute hover:text-ink']"
      >
        Semua Kelas · {{ studentsStore.items.length }}
      </button>
      <button
        v-for="cls in classesStore.items"
        :key="cls.id"
        @click="activeClass = cls.id"
        :class="['px-3 py-1.5 rounded-full text-sm font-medium transition-colors border', activeClass === cls.id ? 'bg-ink text-paper border-ink' : 'border-rule-strong text-mute hover:text-ink']"
      >
        {{ cls.name }} · {{ countByClass[cls.id] ?? 0 }}
      </button>
    </div>

    <UiCard class="!p-0 overflow-x-auto">
      <table class="w-full text-sm">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold w-10 table-cell">#</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Nama</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Kelas</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold table-cell">NIS</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Saldo</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold table-cell">Aktivitas</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(s, i) in ranked" :key="s.id" class="border-b border-rule last:border-0 hover:bg-paper-2/50">
            <td class="px-4 py-3 font-mono text-mute text-xs table-cell">{{ String(i + 1).padStart(2, '0') }}</td>
            <td class="px-4 py-3 font-medium text-ink">{{ s.full_name }}</td>
            <td class="px-4 py-3"><UiBadge variant="mute">{{ classMap[s.class_id] ?? '—' }}</UiBadge></td>
            <td class="px-4 py-3 font-mono text-mute text-xs table-cell">{{ s.nis }}</td>
            <td class="px-4 py-3 text-right font-mono font-semibold text-ink">{{ fmtRupiah(s.balance ?? 0) }}</td>
            <td class="px-4 py-3 text-right text-xs text-mute table-cell">
              {{ s.last_transaction_date ? fmtRelative(s.last_transaction_date) : '—' }}
            </td>
          </tr>
        </tbody>
        <tfoot class="border-t-2 border-rule bg-paper-2">
          <tr>
            <td colspan="5" class="px-4 py-3 font-semibold text-ink text-sm">TOTAL ({{ filtered.length }} siswa)</td>
            <td class="px-4 py-3 text-right font-mono font-bold text-ink">{{ fmtRupiah(totalBalance) }}</td>
            <td class="hidden md:table-cell" />
          </tr>
        </tfoot>
      </table>
    </UiCard>
  </div>
</template>
