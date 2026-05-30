<script setup lang="ts">
defineProps<{
  variant?: 'default' | 'accent' | 'mute'
}>()
</script>

<template>
  <span :class="[
    'inline-flex items-center px-2 py-0.5 rounded-full text-[11px] font-medium',
    !$props.variant || $props.variant === 'default' ? 'bg-paper-2 text-ink' : '',
    $props.variant === 'accent' ? 'bg-accent-soft text-accent' : '',
    $props.variant === 'mute' ? 'bg-paper-3 text-mute' : '',
  ]">
    <slot />
  </span>
</template>
