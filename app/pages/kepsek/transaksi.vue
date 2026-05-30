<script setup lang="ts">
definePageMeta({ layout: 'default' })

const classesStore = useClassesStore()
const txStore = useTransactionsStore()
const { fmtRupiah } = useFormat()
const { downloadCSV } = useExport()

await classesStore.fetchAll()

const filters = reactive({
  student: '',
  type: 'all',
  classId: '',
  from: '',
  to: '',
})

const loading = ref(false)

async function applyFilters() {
  loading.value = true
  await txStore.fetchAll({
    type: filters.type,
    classId: filters.classId || undefined,
    from: filters.from || undefined,
    to: filters.to || undefined,
  })
  loading.value = false
}

await applyFilters()

const displayed = computed(() => {
  if (!filters.student) return txStore.items
  const q = filters.student.toLowerCase()
  return txStore.items.filter(t =>
    t.student_name?.toLowerCase().includes(q) || t.student_nis?.includes(q)
  )
})

function exportData() {
  const rows = [
    ['Tanggal', 'Siswa', 'Kelas', 'Jenis', 'Nominal', 'Saldo Setelah', 'Dicatat oleh', 'Catatan'],
    ...displayed.value.map(t => [
      t.transaction_date,
      t.student_name ?? '',
      t.class_name ?? '',
      t.type === 'deposit' ? 'Setoran' : 'Penarikan',
      t.amount,
      t.balance_after,
      t.recorder_name ?? '',
      t.note ?? '',
    ]),
  ]
  downloadCSV('audit-transaksi.csv', rows)
}
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="AUDIT"
      title="Riwayat Transaksi Sekolah"
      subtitle="Audit trail seluruh transaksi yang tercatat. Tidak ada yang dapat dihapus."
    >
      <template #actions>
        <UiBtn icon="download" @click="exportData">Export ({{ displayed.length }})</UiBtn>
      </template>
    </UiPageHeader>

    <!-- Filter Card -->
    <UiCard class="mb-5">
      <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-5 gap-3">
        <UiInput v-model="filters.student" icon="search" placeholder="Cari siswa (nama/NIS)" aria-label="Cari siswa" />
        <UiSelect v-model="filters.type" aria-label="Filter jenis transaksi">
          <option value="all">Semua Jenis</option>
          <option value="deposit">Setoran</option>
          <option value="withdrawal">Penarikan</option>
        </UiSelect>
        <UiSelect v-model="filters.classId" aria-label="Filter kelas">
          <option value="">Semua Kelas</option>
          <option v-for="cls in classesStore.items" :key="cls.id" :value="cls.id">{{ cls.name }}</option>
        </UiSelect>
        <UiInput v-model="filters.from" type="date" aria-label="Tanggal mulai" />
        <UiInput v-model="filters.to" type="date" aria-label="Tanggal akhir" />
      </div>
      <div class="mt-3 flex items-center justify-between gap-3">
        <p class="text-xs text-mute">Menampilkan maks. 200 transaksi terbaru. Gunakan filter tanggal untuk rentang spesifik.</p>
        <UiBtn @click="applyFilters" :loading="loading">Terapkan Filter</UiBtn>
      </div>
    </UiCard>

    <UiEmpty
      v-if="!displayed.length"
      icon="receipt"
      title="Tidak ada transaksi cocok"
      hint="Coba longgarkan filter."
    />

    <div v-else class="bg-surface border border-rule rounded-lg shadow-sm overflow-x-auto">
      <table class="w-full text-sm min-w-[420px]">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Tanggal</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Siswa</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">Kelas</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Jenis</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Nominal</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden sm:table-cell">Saldo Setelah</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">Oleh</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="t in displayed" :key="t.id" class="border-b border-rule last:border-0 hover:bg-paper-2/50">
            <td class="px-4 py-3 text-xs text-mute whitespace-nowrap">{{ t.transaction_date }}</td>
            <td class="px-4 py-3">
              <p class="font-medium text-ink">{{ t.student_name }}</p>
            </td>
            <td class="px-4 py-3 hidden md:table-cell"><UiBadge variant="mute">{{ t.class_name }}</UiBadge></td>
            <td class="px-4 py-3">
              <span :class="['inline-flex items-center gap-1.5 text-xs font-medium', t.type === 'deposit' ? 'text-accent' : 'text-ink']">
                <UiIcon :name="t.type === 'deposit' ? 'arrow-down' : 'arrow-up'" :size="12" />
                <span class="hidden sm:inline">{{ t.type === 'deposit' ? 'Setoran' : 'Penarikan' }}</span>
              </span>
            </td>
            <td class="px-4 py-3 text-right font-mono" :class="t.type === 'deposit' ? 'text-accent' : 'text-ink'">
              {{ t.type === 'deposit' ? '+' : '−' }} {{ fmtRupiah(t.amount) }}
            </td>
            <td class="px-4 py-3 text-right font-mono text-mute text-xs hidden sm:table-cell">{{ fmtRupiah(t.balance_after) }}</td>
            <td class="px-4 py-3 text-xs text-mute hidden md:table-cell">{{ t.recorder_name?.split(' ')[0] ?? '—' }}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>
