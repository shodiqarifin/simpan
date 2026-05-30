<script setup lang="ts">
const props = defineProps<{ name: string; size?: number }>()
const sz = computed(() => props.size ?? 40)
const initials = computed(() => {
  const parts = props.name.trim().split(' ')
  return parts.length >= 2
    ? ((parts[0]?.[0] ?? '') + (parts[parts.length - 1]?.[0] ?? '')).toUpperCase()
    : props.name.slice(0, 2).toUpperCase()
})
</script>

<template>
  <div
    :style="{ width: sz + 'px', height: sz + 'px', fontSize: sz * 0.35 + 'px' }"
    class="rounded-full bg-paper-3 text-ink font-semibold flex items-center justify-center flex-shrink-0 select-none"
  >
    {{ initials }}
  </div>
</template>
