<script setup lang="ts">
defineProps<{
  label: string
  value: string
  sub?: string
  accent?: boolean
}>()
</script>

<template>
  <div :class="['rounded-lg p-4 border', accent ? 'bg-ink border-ink text-paper' : 'bg-surface border-rule shadow-sm']">
    <p :class="['text-eyebrow uppercase tracking-widest mb-1', accent ? 'text-accent' : 'text-mute']">{{ label }}</p>
    <p :class="['font-serif text-[22px] md:text-[28px] leading-[1.1]', accent ? 'text-paper' : 'text-ink']">{{ value }}</p>
    <p v-if="sub" :class="['text-xs mt-0.5', accent ? 'text-paper/60' : 'text-mute']">{{ sub }}</p>
  </div>
</template>
