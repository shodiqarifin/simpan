<script setup lang="ts">
defineProps<{ to: string; label: string }>()
</script>

<template>
  <NuxtLink :to="to" class="inline-flex items-center gap-1.5 text-sm text-mute hover:text-ink transition-colors mb-4">
    <UiIcon name="arrow-left" :size="14" />
    {{ label }}
  </NuxtLink>
</template>
