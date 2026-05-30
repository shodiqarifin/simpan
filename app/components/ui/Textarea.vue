<script setup lang="ts">
const props = defineProps<{
  modelValue?: string
  placeholder?: string
  rows?: number
  disabled?: boolean
  id?: string
  name?: string
  ariaLabel?: string
}>()
defineEmits<{ 'update:modelValue': [value: string] }>()

const autoId = useId()
const injectedFieldId = inject<Ref<string> | undefined>('ui-field-id', undefined)
const fieldId = computed(() => props.id ?? injectedFieldId?.value ?? autoId)
</script>

<template>
  <textarea
    :id="fieldId"
    :name="name ?? fieldId"
    :aria-label="ariaLabel"
    :value="modelValue"
    :placeholder="placeholder"
    :rows="rows ?? 3"
    :disabled="disabled"
    @input="$emit('update:modelValue', ($event.target as HTMLTextAreaElement).value)"
    class="w-full px-3 py-[10px] border border-rule-strong bg-surface text-sm text-ink placeholder:text-mute/60 rounded-md transition-all focus:outline-none focus:border-ink focus:shadow-[0_0_0_3px_rgba(22,21,18,0.08)] disabled:opacity-50 resize-none"
  />
</template>
