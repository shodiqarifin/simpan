<script setup lang="ts">
defineProps<{
  tone?: 'info' | 'warn' | 'danger'
}>()
</script>

<template>
  <div :class="[
    'flex gap-3 p-3.5 rounded-md text-sm border',
    !$props.tone || $props.tone === 'info' ? 'bg-paper-2 border-rule text-ink' : '',
    $props.tone === 'warn' ? 'bg-warn-bg border-accent/20 text-accent-2' : '',
    $props.tone === 'danger' ? 'bg-red-50 border-danger/20 text-danger' : '',
  ]">
    <UiIcon
      :name="$props.tone === 'danger' ? 'alert-triangle' : 'info'"
      :size="15"
      class="flex-shrink-0 mt-0.5"
    />
    <div><slot /></div>
  </div>
</template>
