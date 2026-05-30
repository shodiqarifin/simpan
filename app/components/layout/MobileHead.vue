<script setup lang="ts">
defineEmits<{ open: [] }>()
</script>

<template>
  <header class="md:hidden flex items-center justify-between px-4 py-3 bg-surface border-b border-rule sticky top-0 z-40">
    <UiLogo />
    <button @click="$emit('open')" class="text-ink p-1">
      <UiIcon name="menu" :size="20" />
    </button>
  </header>
</template>
