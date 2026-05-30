<script setup lang="ts">
defineProps<{ color?: string; size?: number }>()
</script>

<template>
  <div class="flex items-center gap-2.5">
    <svg :width="$props.size ?? 24" :height="$props.size ?? 24" viewBox="0 0 24 24" fill="none" :stroke="$props.color ?? 'currentColor'" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
      <path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" />
    </svg>
    <span class="font-sans font-bold text-sm tracking-widest uppercase" :style="{ color: $props.color ?? 'currentColor' }">SIMPAN</span>
  </div>
</template>
