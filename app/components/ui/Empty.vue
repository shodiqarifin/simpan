<script setup lang="ts">
defineProps<{
  icon?: string
  title: string
  hint?: string
}>()
</script>

<template>
  <div class="flex flex-col items-center justify-center py-16 text-center">
    <div v-if="icon" class="w-12 h-12 rounded-full bg-paper-2 flex items-center justify-center mb-4 text-mute">
      <UiIcon :name="icon" :size="22" />
    </div>
    <h3 class="font-serif text-[22px] text-ink mb-1">{{ title }}</h3>
    <p v-if="hint" class="text-sm text-mute max-w-xs">{{ hint }}</p>
    <div v-if="$slots.default" class="mt-4">
      <slot />
    </div>
  </div>
</template>
