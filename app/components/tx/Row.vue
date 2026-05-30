<script setup lang="ts">
const props = defineProps<{
  tx: {
    type: string
    amount: number
    balance_after: number
    transaction_date: string
    note: string | null
    student_name?: string
  }
  showStudent?: boolean
}>()

const { fmtRupiah, fmtDateShort } = useFormat()
const isDeposit = computed(() => props.tx.type === 'deposit')
</script>

<template>
  <div class="flex items-center gap-3 py-3 border-b border-rule last:border-0">
    <div :class="[
      'w-8 h-8 rounded-full flex items-center justify-center flex-shrink-0',
      isDeposit ? 'bg-accent-soft text-accent' : 'bg-paper-3 text-ink',
    ]">
      <UiIcon :name="isDeposit ? 'arrow-down' : 'arrow-up'" :size="14" />
    </div>
    <div class="flex-1 min-w-0">
      <p v-if="showStudent" class="text-sm font-medium text-ink truncate">{{ tx.student_name }}</p>
      <p class="text-sm text-ink">{{ isDeposit ? 'Setoran' : 'Penarikan' }}</p>
      <p class="text-xs text-mute">{{ fmtDateShort(tx.transaction_date) }}<span v-if="tx.note"> · {{ tx.note }}</span></p>
    </div>
    <div class="text-right flex-shrink-0">
      <p :class="['font-mono text-[14.5px] font-medium', isDeposit ? 'text-accent' : 'text-ink']">
        {{ isDeposit ? '+' : '−' }} {{ fmtRupiah(tx.amount) }}
      </p>
      <p class="font-mono text-[11.5px] text-mute">{{ fmtRupiah(tx.balance_after) }}</p>
    </div>
  </div>
</template>
