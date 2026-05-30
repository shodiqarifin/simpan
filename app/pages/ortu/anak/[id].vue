<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const studentId = computed(() => route.params.id as string)

const supabase = useSupabaseClient()
const auth = useAuthStore()
const txStore = useTransactionsStore()
const { fmtRupiah, fmtDateShort } = useFormat()

const { data: student, pending } = await useAsyncData(`ortu-anak-${studentId.value}`, async () => {
  const { data } = await supabase
    .from('students')
    .select('*, class:classes(name)')
    .eq('id', studentId.value)
    .single()
  return data ? { ...data, class_name: (data as any).class?.name ?? '—' } : null
})

const { data: siblingCount } = await useAsyncData('ortu-sibling-count', async () => {
  const { count } = await supabase
    .from('parent_students')
    .select('*', { count: 'exact', head: true })
    .eq('user_id', auth.profile!.id)
  return count ?? 0
})

await txStore.fetchByStudent(studentId.value)

const balance = computed(() => txStore.items[0]?.balance_after ?? 0)

const activeFilter = ref<'all' | 'deposit' | 'withdrawal'>('all')
const from = ref('')
const to = ref('')

const displayed = computed(() => {
  let list = txStore.items
  if (activeFilter.value !== 'all') list = list.filter(t => t.type === activeFilter.value)
  if (from.value) list = list.filter(t => t.transaction_date >= from.value)
  if (to.value) list = list.filter(t => t.transaction_date <= to.value)
  return list
})

const monthlySummary = computed(() => {
  const now = new Date()
  return Array.from({ length: 3 }, (_, i) => {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1)
    const month = d.toLocaleDateString('id-ID', { month: 'long', year: 'numeric' })
    const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`
    const txs = txStore.items.filter(t => t.transaction_date.startsWith(key))
    const deposit = txs.filter(t => t.type === 'deposit').reduce((s, t) => s + t.amount, 0)
    const withdrawal = txs.filter(t => t.type === 'withdrawal').reduce((s, t) => s + t.amount, 0)
    return { month, deposit, withdrawal, count: txs.length }
  })
})
</script>

<template>
  <div>
    <UiBackLink v-if="(siblingCount ?? 0) > 1" to="/ortu" label="Semua anak" />

    <div v-if="pending" class="text-sm text-mute py-8">Memuat…</div>

    <template v-else-if="student">
      <UiPageHeader
        :eyebrow="student.class_name"
        :title="student.full_name"
        :subtitle="`NIS ${student.nis}`"
      />

      <!-- Passbook Hero -->
      <div class="relative rounded-lg overflow-hidden mb-6 shadow-md" style="background: linear-gradient(135deg, #161512 0%, #2a2823 100%)">
        <div class="absolute inset-0 pointer-events-none" style="background: repeating-linear-gradient(45deg, rgba(168,80,31,0.04) 0px, rgba(168,80,31,0.04) 1px, transparent 1px, transparent 21px)" />
        <div class="relative p-5 md:p-7">
          <p class="text-eyebrow text-accent uppercase tracking-widest mb-4">Saldo Tabungan</p>
          <p class="font-mono text-[32px] md:text-[40px] font-medium text-paper leading-none tracking-[-0.02em] mb-6">
            {{ fmtRupiah(balance) }}
          </p>
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4 border-t border-paper/15 pt-4">
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Pemilik</p>
              <p class="text-sm text-paper font-medium">{{ student.full_name }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Kelas</p>
              <p class="text-sm text-paper">{{ student.class_name }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">NIS</p>
              <p class="text-sm text-paper font-mono">{{ student.nis }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Transaksi</p>
              <p class="text-sm text-paper">{{ txStore.items.length }} total</p>
            </div>
          </div>
        </div>
      </div>

      <!-- Monthly Summary -->
      <div class="grid grid-cols-1 md:grid-cols-3 gap-3 mb-6">
        <div v-for="m in monthlySummary" :key="m.month" class="bg-surface border border-rule rounded-lg p-4">
          <p class="text-xs font-medium text-mute uppercase tracking-wider mb-2">{{ m.month }}</p>
          <p class="text-sm text-accent font-medium">+ {{ fmtRupiah(m.deposit) }}</p>
          <p class="text-sm text-ink">− {{ fmtRupiah(m.withdrawal) }}</p>
          <p class="text-xs text-mute mt-1">{{ m.count }} transaksi</p>
        </div>
      </div>

      <!-- Filter -->
      <div class="bg-surface border border-rule rounded-lg p-4 mb-4 flex flex-wrap gap-3 items-center">
        <div class="flex border border-rule-strong rounded-md overflow-hidden text-sm">
          <button v-for="f in [{ v: 'all', l: 'Semua' }, { v: 'deposit', l: 'Setoran' }, { v: 'withdrawal', l: 'Penarikan' }]"
            :key="f.v"
            @click="activeFilter = f.v as any"
            :class="['px-3 py-1.5 font-medium transition-colors', activeFilter === f.v ? 'bg-ink text-paper' : 'text-mute hover:text-ink']"
          >
            {{ f.l }}
          </button>
        </div>
        <UiDatePicker v-model="from" label="Dari" placeholder="Semua tanggal" />
        <UiDatePicker v-model="to" label="Sampai" placeholder="Semua tanggal" />
        <button
          v-if="from || to"
          @click="from = ''; to = ''"
          class="text-xs text-mute hover:text-ink transition-colors underline underline-offset-2"
        >Reset</button>
      </div>

      <!-- Transactions -->
      <UiCard>
        <div class="flex items-center justify-between mb-2">
          <h2 class="font-serif text-[26px] text-ink">Riwayat Transaksi</h2>
          <span class="text-xs text-mute">Menampilkan {{ displayed.length }} dari {{ txStore.items.length }} transaksi</span>
        </div>
        <UiEmpty v-if="!displayed.length" icon="receipt" title="Tidak ada transaksi" hint="Coba longgarkan filter." />
        <TxRow v-else v-for="tx in displayed" :key="tx.id" :tx="tx" />
      </UiCard>
    </template>

    <UiEmpty v-else icon="alert-triangle" title="Data tidak ditemukan" hint="Siswa tidak ditemukan atau Anda tidak memiliki akses." />
  </div>
</template>
