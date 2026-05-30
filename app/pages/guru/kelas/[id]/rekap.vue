<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const classId = computed(() => route.params.id as string)

const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const txStore = useTransactionsStore()
const { fmtRupiah } = useFormat()
const { downloadCSV } = useExport()

await Promise.all([
  classesStore.fetchAll(),
  studentsStore.fetchByClass(classId.value),
  txStore.fetchAll({ classId: classId.value }),
])

const cls = computed(() => classesStore.byId(classId.value))
const ranked = computed(() => [...studentsStore.items].sort((a, b) => (b.balance ?? 0) - (a.balance ?? 0)))
const totalBalance = computed(() => studentsStore.items.reduce((s, st) => s + (st.balance ?? 0), 0))
const totalDeposit = computed(() => txStore.items.filter(t => t.type === 'deposit').reduce((s, t) => s + t.amount, 0))
const totalWithdrawal = computed(() => txStore.items.filter(t => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0))

function exportSaldo() {
  const rows = [
    ['Nama Siswa', 'NIS', 'Saldo'],
    ...ranked.value.map(s => [s.full_name, s.nis, s.balance ?? 0]),
  ]
  downloadCSV(`rekap-saldo-${cls.value?.name}.csv`, rows)
}

function exportTransaksi() {
  const rows = [
    ['Tanggal', 'Nama Siswa', 'Jenis', 'Nominal', 'Saldo Setelah', 'Catatan'],
    ...txStore.items.map(t => [
      t.transaction_date,
      t.student_name ?? '',
      t.type === 'deposit' ? 'Setoran' : 'Penarikan',
      t.amount,
      t.balance_after,
      t.note ?? '',
    ]),
  ]
  downloadCSV(`transaksi-${cls.value?.name}.csv`, rows)
}
</script>

<template>
  <div>
    <UiBackLink :to="`/guru/kelas/${classId}`" :label="cls?.name ?? 'Kelas'" />
    <UiPageHeader
      :eyebrow="cls?.name"
      title="Rekap & Export"
      subtitle="Ringkasan saldo dan transaksi sepanjang periode."
    />

    <!-- Stats -->
    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
      <UiStat label="Total Tabungan Kelas" :value="fmtRupiah(totalBalance)" accent />
      <UiStat label="Total Setoran" :value="fmtRupiah(totalDeposit)" />
      <UiStat label="Total Penarikan" :value="fmtRupiah(totalWithdrawal)" />
      <UiStat label="Rata-rata Saldo" :value="fmtRupiah(studentsStore.items.length ? totalBalance / studentsStore.items.length : 0)" />
    </div>

    <!-- Export Cards -->
    <div class="grid md:grid-cols-2 gap-3 mb-6">
      <UiCard>
        <h3 class="font-medium text-ink mb-1">Rekap Saldo per Siswa (CSV)</h3>
        <p class="text-sm text-mute mb-4">Daftar siswa dengan saldo akhir. Format: CSV (Excel).</p>
        <UiBtn variant="ghost" icon="download" @click="exportSaldo">Unduh CSV</UiBtn>
      </UiCard>
      <UiCard>
        <h3 class="font-medium text-ink mb-1">Riwayat Lengkap Transaksi</h3>
        <p class="text-sm text-mute mb-4">Seluruh transaksi kelas dengan tanggal, nominal, saldo, catatan.</p>
        <UiBtn variant="ghost" icon="download" @click="exportTransaksi">Unduh CSV</UiBtn>
      </UiCard>
    </div>

    <!-- Table -->
    <UiCard class="!p-0 overflow-x-auto">
      <table class="w-full text-sm">
        <thead class="bg-paper-2 border-b border-rule">
          <tr>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold w-10 hidden sm:table-cell">#</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Nama</th>
            <th class="text-left px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden sm:table-cell">NIS</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold">Saldo</th>
            <th class="text-right px-4 py-3 text-eyebrow text-mute uppercase tracking-widest font-semibold hidden md:table-cell">% Total</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(s, i) in ranked" :key="s.id" class="border-b border-rule last:border-0 hover:bg-paper-2/50">
            <td class="px-4 py-3 font-mono text-mute text-xs hidden sm:table-cell">{{ String(i + 1).padStart(2, '0') }}</td>
            <td class="px-4 py-3 font-medium text-ink">{{ s.full_name }}</td>
            <td class="px-4 py-3 font-mono text-mute hidden sm:table-cell">{{ s.nis }}</td>
            <td class="px-4 py-3 text-right font-mono text-ink font-semibold">{{ fmtRupiah(s.balance ?? 0) }}</td>
            <td class="px-4 py-3 text-right hidden md:table-cell">
              <div class="flex items-center gap-2 justify-end">
                <div class="w-20 h-1.5 bg-paper-3 rounded-full overflow-hidden">
                  <div class="h-full bg-accent rounded-full" :style="{ width: totalBalance ? `${((s.balance ?? 0) / totalBalance) * 100}%` : '0%' }" />
                </div>
                <span class="text-xs text-mute w-8 text-right">{{ totalBalance ? Math.round(((s.balance ?? 0) / totalBalance) * 100) : 0 }}%</span>
              </div>
            </td>
          </tr>
        </tbody>
        <tfoot class="border-t-2 border-rule bg-paper-2">
          <tr>
            <td colspan="2" class="px-4 py-3 font-semibold text-ink text-sm">TOTAL ({{ studentsStore.items.length }} siswa)</td>
            <td class="px-4 py-3 text-right font-mono font-bold text-ink">{{ fmtRupiah(totalBalance) }}</td>
            <td class="hidden md:table-cell" />
          </tr>
        </tfoot>
      </table>
    </UiCard>
  </div>
</template>
