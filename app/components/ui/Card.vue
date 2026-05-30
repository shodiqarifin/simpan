<script setup lang="ts">
defineProps<{ class?: string }>()
</script>

<template>
  <div :class="['bg-surface border border-rule rounded-lg p-4 sm:p-5 mb-6 shadow-sm', $props.class]">
    <slot />
  </div>
</template>
