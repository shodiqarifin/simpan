<script setup lang="ts">
definePageMeta({ layout: 'public' })

const route = useRoute()
const supabase = useSupabaseClient()
const { fmtRupiah } = useFormat()

const code = computed(() => String(route.params.kode).toUpperCase())

const { data: student, pending } = await useAsyncData(
  `akses-${code.value}`,
  async () => {
    const { data, error } = await supabase.rpc('get_student_by_code', { p_code: code.value })
    if (error) throw error
    return data?.[0] ?? null
  },
)

const activeFilter = ref<'all' | 'deposit' | 'withdrawal'>('all')
const from = ref('')
const to = ref('')

const txList = computed(() => {
  if (!student.value?.txs) return []
  let list = [...student.value.txs]
  if (activeFilter.value !== 'all') list = list.filter((t: any) => t.type === activeFilter.value)
  if (from.value) list = list.filter((t: any) => t.transaction_date >= from.value)
  if (to.value) list = list.filter((t: any) => t.transaction_date <= to.value)
  return list
})

const balance = computed(() => student.value?.balance ?? 0)

const monthlySummary = computed(() => {
  if (!student.value?.txs?.length) return []
  const now = new Date()
  return Array.from({ length: 3 }, (_, i) => {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1)
    const month = d.toLocaleDateString('id-ID', { month: 'long', year: 'numeric' })
    const key = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`
    const txs = student.value!.txs.filter((t: any) => t.transaction_date.startsWith(key))
    const deposit = txs.filter((t: any) => t.type === 'deposit').reduce((s: number, t: any) => s + t.amount, 0)
    const withdrawal = txs.filter((t: any) => t.type === 'withdrawal').reduce((s: number, t: any) => s + t.amount, 0)
    return { month, deposit, withdrawal, count: txs.length }
  })
})
</script>

<template>
  <div>
    <!-- Loading -->
    <div v-if="pending" class="flex items-center justify-center py-20 text-mute text-sm">
      Memuat data…
    </div>

    <!-- Error / not found -->
    <UiEmpty v-else-if="!student" icon="alert-triangle" title="Kode tidak ditemukan"
      hint="Pastikan kode 6 karakter sudah benar. Kode diberikan oleh wali kelas anak Anda.">
      <UiBtn @click="navigateTo('/login')">Kembali ke Halaman Masuk</UiBtn>
    </UiEmpty>

    <!-- Student data -->
    <template v-else>
      <!-- Eyebrow -->
      <p class="text-eyebrow text-mute uppercase tracking-widest mb-4">
        Akses kode · {{ code }}
      </p>

      <!-- Passbook Hero -->
      <div class="relative rounded-lg overflow-hidden mb-6 shadow-md"
        style="background: linear-gradient(135deg, #161512 0%, #2a2823 100%)">
        <div class="absolute inset-0 pointer-events-none"
          style="background: repeating-linear-gradient(45deg, rgba(168,80,31,0.04) 0px, rgba(168,80,31,0.04) 1px, transparent 1px, transparent 21px)" />
        <div class="relative p-7">
          <p class="text-eyebrow text-accent uppercase tracking-widest mb-4">Saldo Tabungan</p>
          <p class="font-mono text-[40px] font-medium text-paper leading-none tracking-[-0.02em] mb-6">
            {{ fmtRupiah(balance) }}
          </p>
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4 border-t border-paper/15 pt-4">
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Pemilik</p>
              <p class="text-sm text-paper font-medium">{{ student.full_name }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">NIS</p>
              <p class="text-sm text-paper font-mono">{{ student.nis }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Transaksi</p>
              <p class="text-sm text-paper">{{ student.txs?.length ?? 0 }} total</p>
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
          <button
            v-for="f in [{ v: 'all', l: 'Semua' }, { v: 'deposit', l: 'Setoran' }, { v: 'withdrawal', l: 'Penarikan' }]"
            :key="f.v" @click="activeFilter = f.v as any"
            :class="['px-3 py-1.5 font-medium transition-colors', activeFilter === f.v ? 'bg-ink text-paper' : 'text-mute hover:text-ink']">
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
          <span class="text-xs text-mute">{{ txList.length }} dari {{ student.txs?.length ?? 0 }} transaksi</span>
        </div>
        <UiEmpty v-if="!txList.length" icon="receipt" title="Tidak ada transaksi" hint="Coba longgarkan filter." />
        <TxRow v-else v-for="tx in txList" :key="tx.id" :tx="tx" />
      </UiCard>

      <!-- Footer note -->
      <p class="text-xs text-center text-mute/50 mt-6">
        Anda mengakses dengan kode unik. Tampilan ini hanya untuk melihat.
        Untuk membuka akun email & dapat memantau lebih dari satu anak, hubungi wali kelas.
      </p>
    </template>
  </div>
</template>
