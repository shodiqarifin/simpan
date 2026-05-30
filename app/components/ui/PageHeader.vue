<script setup lang="ts">
defineProps<{
  eyebrow?: string
  title: string
  subtitle?: string
}>()
</script>

<template>
  <div class="mb-6">
    <p v-if="eyebrow" class="text-eyebrow text-mute uppercase tracking-widest mb-1">{{ eyebrow }}</p>
    <div class="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-2 sm:gap-4">
      <div class="min-w-0">
        <h1 class="font-serif text-[28px] md:text-[46px] leading-[1.05] md:leading-[1.02] tracking-[-0.01em] text-ink">{{ title }}</h1>
        <p v-if="subtitle" class="text-sm text-mute mt-1">{{ subtitle }}</p>
      </div>
      <div v-if="$slots.actions" class="flex items-center gap-2 flex-shrink-0">
        <slot name="actions" />
      </div>
    </div>
  </div>
</template>
