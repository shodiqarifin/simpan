<script setup lang="ts">
defineProps<{
  variant?: 'primary' | 'ghost' | 'danger'
  size?: 'sm' | 'md' | 'lg'
  icon?: string
  iconRight?: string
  disabled?: boolean
  loading?: boolean
  type?: 'button' | 'submit' | 'reset'
}>()
</script>

<template>
  <button
    :type="type ?? 'button'"
    :disabled="disabled || loading"
    :class="[
      'inline-flex items-center justify-center gap-2 font-sans font-medium transition-all duration-150 disabled:opacity-50 disabled:cursor-not-allowed',
      size === 'sm' ? 'h-7 px-3 text-xs rounded-sm' : size === 'lg' ? 'h-[46px] px-6 text-[13.5px] rounded-md' : 'h-[38px] px-4 text-[13.5px] rounded-md',
      variant === 'ghost'
        ? 'bg-transparent text-ink border border-rule-strong hover:bg-paper-2'
        : variant === 'danger'
          ? 'bg-ink text-paper border border-ink hover:bg-danger'
          : 'bg-ink text-paper border border-ink hover:bg-accent',
    ]"
  >
    <UiIcon v-if="icon" :name="icon" :size="size === 'sm' ? 14 : 16" />
    <slot />
    <UiIcon v-if="iconRight" :name="iconRight" :size="size === 'sm' ? 14 : 16" />
    <span v-if="loading" class="text-[13px] opacity-70">…</span>
  </button>
</template>
