<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const classId = computed(() => route.params.id as string)
const studentId = computed(() => route.params.sid as string)

const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const txStore = useTransactionsStore()
const { push } = useToast()
const { fmtRupiah, fmtDate } = useFormat()

await Promise.all([
  classesStore.fetchAll(),
  studentsStore.fetchByClass(classId.value),
  txStore.fetchByStudent(studentId.value),
])

const cls = computed(() => classesStore.byId(classId.value))
const student = computed(() => studentsStore.byId(studentId.value))
const balance = computed(() => student.value?.balance ?? 0)

const type = ref<'deposit' | 'withdrawal'>('deposit')
const amount = ref('')
const txDate = ref(new Date().toISOString().slice(0, 10))
const note = ref('')
const loading = ref(false)
const error = ref('')
const showConfirm = ref(false)

const amountNum = computed(() => Number(String(amount.value).replace(/\D/g, '')) || 0)
const balanceAfter = computed(() => type.value === 'deposit' ? balance.value + amountNum.value : balance.value - amountNum.value)

const quickAmounts = [5_000, 10_000, 20_000, 50_000, 100_000]

function validate(): boolean {
  error.value = ''
  if (amountNum.value < 1000) {
    error.value = 'Nominal minimal Rp 1.000.'
    return false
  }
  if (type.value === 'withdrawal' && amountNum.value > balance.value) {
    error.value = `Penarikan melebihi saldo. Saldo saat ini ${fmtRupiah(balance.value)}.`
    return false
  }
  return true
}

function submit() {
  if (!validate()) return
  showConfirm.value = true
}

async function confirm() {
  loading.value = true
  try {
    await txStore.add({
      student_id: studentId.value,
      type: type.value,
      amount: amountNum.value,
      note: note.value || undefined,
      transaction_date: txDate.value,
    })
    await studentsStore.fetchByClass(classId.value)
    push(`Transaksi berhasil dicatat.`, 'accent')
    showConfirm.value = false
    amount.value = ''
    note.value = ''
  } catch (e: any) {
    push(e.message ?? 'Terjadi kesalahan.', 'ink')
  } finally {
    loading.value = false
  }
}

function formatAmount(e: Event) {
  const raw = (e.target as HTMLInputElement).value.replace(/\D/g, '')
  amount.value = raw
}
</script>

<template>
  <div>
    <UiBackLink :to="`/guru/kelas/${classId}`" :label="`Daftar siswa ${cls?.name ?? ''}`" />

    <UiPageHeader
      :eyebrow="cls?.name"
      :title="student?.full_name ?? '…'"
      :subtitle="`NIS ${student?.nis} · Kode akses ortu ${student?.access_code}`"
    />

    <div class="block md:grid md:grid-cols-[1.4fr_1fr] gap-5 mb-8">
      <!-- Passbook Hero -->
      <div class="relative rounded-lg overflow-hidden shadow-md mb-6 md:mb-0" style="background: linear-gradient(135deg, #161512 0%, #2a2823 100%)">
        <div class="absolute inset-0 pointer-events-none" style="background: repeating-linear-gradient(45deg, rgba(168,80,31,0.04) 0px, rgba(168,80,31,0.04) 1px, transparent 1px, transparent 21px)" />
        <div class="relative p-5 md:p-7">
          <p class="text-eyebrow text-accent uppercase tracking-widest mb-4">Saldo Tabungan</p>
          <p class="font-serif text-xs italic text-paper/50 mb-1">{{ cls?.name }}</p>
          <p class="font-mono text-[32px] md:text-[40px] font-medium text-paper leading-none tracking-[-0.02em] mb-6">
            {{ fmtRupiah(balance) }}
          </p>
          <div class="grid grid-cols-3 gap-4 border-t border-paper/15 pt-4">
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Pemilik</p>
              <p class="text-sm text-paper font-medium truncate">{{ student?.full_name }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">No. Buku</p>
              <p class="text-sm text-paper font-mono">{{ student?.nis }}</p>
            </div>
            <div>
              <p class="text-[10px] text-paper/40 uppercase tracking-wider mb-0.5">Transaksi</p>
              <p class="text-sm text-paper">{{ txStore.items.length }}</p>
            </div>
          </div>
        </div>
      </div>

      <!-- Form Card -->
      <UiCard>
        <p class="text-eyebrow text-mute uppercase tracking-widest mb-4">Catat Transaksi Baru</p>

        <!-- Type Toggle -->
        <div class="grid grid-cols-2 gap-2 mb-4">
          <button
            @click="type = 'deposit'; error = ''"
            :class="['flex items-center justify-center gap-2 px-3 py-2.5 rounded-md border text-sm font-medium transition-all', type === 'deposit' ? 'bg-accent-soft border-accent text-accent' : 'border-rule-strong text-mute hover:text-ink']"
          >
            <UiIcon name="arrow-down" :size="14" />
            Setoran
          </button>
          <button
            @click="type = 'withdrawal'; error = ''"
            :class="['flex items-center justify-center gap-2 px-3 py-2.5 rounded-md border text-sm font-medium transition-all', type === 'withdrawal' ? 'bg-paper-3 border-ink text-ink' : 'border-rule-strong text-mute hover:text-ink']"
          >
            <UiIcon name="arrow-up" :size="14" />
            Penarikan
          </button>
        </div>

        <!-- Amount Input -->
        <div class="mb-3">
          <div class="relative flex items-center border border-rule-strong rounded-md bg-surface focus-within:border-ink focus-within:shadow-[0_0_0_3px_rgba(22,21,18,0.08)] transition-all">
            <span class="font-serif text-[16px] sm:text-[22px] text-mute px-3">Rp</span>
            <input
              id="tx-amount"
              name="tx-amount"
              :value="amount ? Number(amount).toLocaleString('id-ID') : ''"
              @input="formatAmount"
              inputmode="numeric"
              placeholder="0"
              class="flex-1 font-mono text-[22px] sm:text-[28px] text-ink bg-transparent py-2 pr-3 focus:outline-none placeholder:text-mute/40"
            />
          </div>
          <p v-if="error" class="text-xs text-accent mt-1.5">{{ error }}</p>
        </div>

        <!-- Quick amounts -->
        <div class="flex flex-wrap gap-1.5 mb-4">
          <button
            v-for="q in quickAmounts"
            :key="q"
            @click="amount = String(q)"
            class="px-2.5 py-1 text-xs font-mono border border-rule-strong rounded-sm text-mute hover:border-ink hover:text-ink transition-colors"
          >
            {{ q >= 1000 ? (q / 1000) + 'rb' : q }}
          </button>
        </div>

        <div class="space-y-3 mb-4">
          <UiField label="Tanggal">
            <UiInput v-model="txDate" type="date" />
          </UiField>
          <UiField label="Keterangan" hint="Opsional">
            <UiInput v-model="note" placeholder="Keterangan singkat" />
          </UiField>
        </div>

        <UiBtn
          @click="submit"
          size="lg"
          class="w-full"
          :variant="type === 'withdrawal' ? 'danger' : 'primary'"
          :disabled="!amountNum"
        >
          {{ type === 'deposit' ? 'Catat Setoran' : 'Catat Penarikan' }}
        </UiBtn>
      </UiCard>
    </div>

    <!-- Riwayat -->
    <div>
      <div class="flex items-center justify-between mb-3">
        <h2 class="font-serif text-[20px] md:text-[26px] text-ink">Riwayat Transaksi</h2>
        <span class="text-xs text-mute">{{ txStore.items.length }} transaksi tercatat</span>
      </div>
      <UiEmpty v-if="!txStore.items.length" icon="receipt" title="Belum ada transaksi" hint="Transaksi pertama akan muncul di sini." />
      <UiCard v-else class="!p-0">
        <TxRow v-for="tx in txStore.items" :key="tx.id" :tx="tx" class="px-5" />
      </UiCard>
    </div>

    <!-- Confirm Modal -->
    <UiModal :open="showConfirm" title="Konfirmasi Transaksi" size="sm" @close="showConfirm = false">
      <div class="space-y-2.5 mb-4">
        <div class="flex justify-between text-sm">
          <span class="text-mute">Jenis</span>
          <span class="font-medium text-ink">{{ type === 'deposit' ? 'Setoran' : 'Penarikan' }}</span>
        </div>
        <div class="flex justify-between text-sm">
          <span class="text-mute">Nominal</span>
          <span class="font-mono font-semibold text-ink">{{ fmtRupiah(amountNum) }}</span>
        </div>
        <div class="flex justify-between text-sm">
          <span class="text-mute">Saldo Setelah</span>
          <span class="font-mono font-semibold" :class="balanceAfter < 0 ? 'text-accent' : 'text-ink'">{{ fmtRupiah(balanceAfter) }}</span>
        </div>
        <div class="flex justify-between text-sm">
          <span class="text-mute">Tanggal</span>
          <span class="text-ink">{{ fmtDate(txDate) }}</span>
        </div>
        <div v-if="note" class="flex justify-between text-sm">
          <span class="text-mute">Catatan</span>
          <span class="text-ink">{{ note }}</span>
        </div>
      </div>
      <UiAlert tone="warn">
        Transaksi tidak dapat dihapus. Kesalahan input hanya bisa diperbaiki dengan transaksi koreksi baru.
      </UiAlert>
      <template #footer>
        <UiBtn variant="ghost" @click="showConfirm = false">Batal</UiBtn>
        <UiBtn
          @click="confirm"
          :variant="type === 'withdrawal' ? 'danger' : 'primary'"
          :loading="loading"
          :disabled="loading"
        >
          {{ loading ? 'Menyimpan…' : 'Ya, Catat' }}
        </UiBtn>
      </template>
    </UiModal>
  </div>
</template>
