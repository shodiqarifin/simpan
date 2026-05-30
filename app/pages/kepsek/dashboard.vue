<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const txStore = useTransactionsStore()
const { fmtRupiah } = useFormat()

await Promise.all([
  classesStore.fetchAll(),
  studentsStore.fetchAll(),
  txStore.fetchAll(),
])

const schoolName = ref('')
const { data: school } = await supabase.from('schools').select('name').eq('id', auth.profile!.school_id).single()
schoolName.value = school?.name ?? ''

const totalBalance = computed(() => studentsStore.items.reduce((s, st) => s + (st.balance ?? 0), 0))
const totalDeposit = computed(() => txStore.items.filter(t => t.type === 'deposit').reduce((s, t) => s + t.amount, 0))
const totalWithdrawal = computed(() => txStore.items.filter(t => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0))

function localDateStr(d: Date): string {
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

const todayStr = localDateStr(new Date())
const todayTx = computed(() => txStore.items.filter(t => t.transaction_date === todayStr))
const todayActivity = computed(() => ({
  count: todayTx.value.length,
  net: todayTx.value.filter(t => t.type === 'deposit').reduce((s, t) => s + t.amount, 0)
    - todayTx.value.filter(t => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0)
}))

const topSavers = computed(() =>
  [...studentsStore.items]
    .sort((a, b) => (b.balance ?? 0) - (a.balance ?? 0))
    .slice(0, 5)
)

const classTotals = computed(() => {
  const map: Record<string, number> = {}
  for (const s of studentsStore.items) {
    if (s.class_id) map[s.class_id] = (map[s.class_id] ?? 0) + s.balance
  }
  return map
})

const recentTx = computed(() => txStore.items.slice(0, 8))

// 7-day chart data
const chartDays = computed(() => {
  return Array.from({ length: 7 }, (_, i) => {
    const d = new Date()
    d.setDate(d.getDate() - (6 - i))
    const key = localDateStr(d)
    const dayTx = txStore.items.filter(t => t.transaction_date === key)
    const label = d.toLocaleDateString('id-ID', { weekday: 'short', day: 'numeric' })
    const deposit = dayTx.filter(t => t.type === 'deposit').reduce((s, t) => s + t.amount, 0)
    const withdrawal = dayTx.filter(t => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0)
    return { key, label, deposit, withdrawal }
  })
})

const chartMax = computed(() => Math.max(...chartDays.value.flatMap(d => [d.deposit, d.withdrawal]), 1))
</script>

<template>
  <div>
    <UiPageHeader
      :eyebrow="`${schoolName}`"
      title="Ringkasan Tabungan"
      subtitle="Pandangan menyeluruh tabungan siswa di seluruh kelas."
    >
      <template #actions>
        <UiBtn variant="ghost" @click="navigateTo('/kepsek/rekap')">Lihat Rekap & Export</UiBtn>
      </template>
    </UiPageHeader>

    <!-- Stats -->
    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
      <UiStat label="Total Saldo Tabungan" :value="fmtRupiah(totalBalance)" accent />
      <UiStat label="Total Setoran" :value="fmtRupiah(totalDeposit)" />
      <UiStat label="Total Penarikan" :value="fmtRupiah(totalWithdrawal)" />
      <UiStat label="Aktivitas Hari Ini" :value="`${todayActivity.count} transaksi`" :sub="fmtRupiah(todayActivity.net)" />
    </div>

    <!-- Dashboard Grid -->
    <div class="block md:grid md:grid-cols-[1.6fr_1fr] gap-5 mb-5">
      <!-- Chart -->
      <UiCard>
        <div class="flex items-center justify-between mb-4">
          <p class="text-eyebrow text-mute uppercase tracking-widest">Aktivitas 7 Hari Terakhir</p>
          <div class="flex items-center gap-3 text-xs text-mute">
            <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-accent inline-block" /> Setoran</span>
            <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-sm bg-ink inline-block" /> Penarikan</span>
          </div>
        </div>
        <div class="flex items-end gap-1 sm:gap-3">
          <div v-for="day in chartDays" :key="day.key" class="flex-1 flex flex-col items-center gap-1.5">
            <div class="flex items-end gap-0.5 w-full justify-center h-[180px]">
              <div class="w-[14px] rounded-t-[2px] bg-accent transition-all duration-500" :style="{ height: `${(day.deposit / chartMax) * 100}%` }" />
              <div class="w-[14px] rounded-t-[2px] bg-ink/70 transition-all duration-500" :style="{ height: `${(day.withdrawal / chartMax) * 100}%` }" />
            </div>
            <p class="text-[10px] text-mute text-center whitespace-nowrap">{{ day.label }}</p>
          </div>
        </div>
      </UiCard>

      <!-- Top Savers -->
      <UiCard>
        <p class="text-eyebrow text-mute uppercase tracking-widest mb-4">5 Penabung Teratas</p>
        <div class="space-y-3">
          <div v-for="(s, i) in topSavers" :key="s.id" class="flex items-center gap-3">
            <span class="font-mono text-xs text-mute w-5 text-right">{{ String(i + 1).padStart(2, '0') }}</span>
            <UiAvatar :name="s.full_name" :size="32" />
            <div class="flex-1 min-w-0">
              <p class="text-sm font-medium text-ink truncate">{{ s.full_name }}</p>
              <p class="text-xs text-mute truncate">{{ classesStore.byId(s.class_id)?.name ?? '—' }}</p>
            </div>
            <span class="font-mono text-sm text-ink font-semibold flex-shrink-0">{{ fmtRupiah(s.balance ?? 0) }}</span>
          </div>
        </div>
      </UiCard>
    </div>

    <!-- Class Breakdown -->
    <UiCard class="mb-5">
      <div class="flex items-center justify-between mb-4">
        <p class="text-eyebrow text-mute uppercase tracking-widest">Rekap per Kelas</p>
        <UiBtn variant="ghost" size="sm" @click="navigateTo('/kepsek/rekap')">Lihat semua →</UiBtn>
      </div>
      <div class="grid gap-3" style="grid-template-columns: repeat(auto-fill, minmax(min(100%, 220px), 1fr))">
        <div v-for="cls in classesStore.items" :key="cls.id" class="border border-rule rounded-lg p-4">
          <div class="flex items-center justify-between mb-2">
            <p class="font-medium text-ink text-sm">{{ cls.name }}</p>
            <UiBadge variant="mute">Tingkat {{ cls.grade }}</UiBadge>
          </div>
          <p class="font-mono text-[18px] font-semibold text-ink mb-2">{{ fmtRupiah(classTotals[cls.id] ?? 0) }}</p>
          <div class="w-full h-1.5 bg-paper-3 rounded-full overflow-hidden mb-2">
            <div class="h-full bg-accent rounded-full" :style="{ width: totalBalance ? `${((classTotals[cls.id] ?? 0) / totalBalance) * 100}%` : '0%' }" />
          </div>
          <p class="text-xs text-mute">{{ cls.student_count }} siswa · {{ cls.teacher_name ?? 'Belum ada wali' }}</p>
        </div>
      </div>
    </UiCard>

    <!-- Recent Transactions -->
    <UiCard>
      <div class="flex items-center justify-between mb-2">
        <p class="text-eyebrow text-mute uppercase tracking-widest">Transaksi Terbaru</p>
        <UiBtn variant="ghost" size="sm" @click="navigateTo('/kepsek/transaksi')">Lihat audit lengkap →</UiBtn>
      </div>
      <UiEmpty v-if="!recentTx.length" icon="receipt" title="Belum ada transaksi" />
      <TxRow v-else v-for="tx in recentTx" :key="tx.id" :tx="tx" :show-student="true" />
    </UiCard>
  </div>
</template>
