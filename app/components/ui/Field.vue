<script setup lang="ts">
const props = defineProps<{
  label?: string
  error?: string
  hint?: string
  required?: boolean
  for?: string
}>()

const autoId = useId()
const fieldId = computed(() => props.for ?? autoId)
provide('ui-field-id', fieldId)
</script>

<template>
  <div class="flex flex-col gap-1.5">
    <label v-if="label" :for="fieldId" class="text-sm font-medium text-ink">
      {{ label }}
      <span v-if="required" class="text-accent ml-0.5">*</span>
    </label>
    <slot />
    <p v-if="error" class="text-xs text-accent">{{ error }}</p>
    <p v-else-if="hint" class="text-xs text-mute">{{ hint }}</p>
  </div>
</template>
