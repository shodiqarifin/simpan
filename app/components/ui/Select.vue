<script setup lang="ts">
const props = defineProps<{
  modelValue?: string | number | null
  disabled?: boolean
  placeholder?: string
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
  <select
    :id="fieldId"
    :name="name ?? fieldId"
    :aria-label="ariaLabel"
    :value="modelValue ?? ''"
    :disabled="disabled"
    @change="$emit('update:modelValue', ($event.target as HTMLSelectElement).value)"
    class="w-full px-3 py-[10px] border border-rule-strong bg-surface text-sm text-ink rounded-md transition-all focus:outline-none focus:border-ink focus:shadow-[0_0_0_3px_rgba(22,21,18,0.08)] disabled:opacity-50 disabled:cursor-not-allowed appearance-none"
  >
    <option v-if="placeholder" value="" disabled>{{ placeholder }}</option>
    <slot />
  </select>
</template>
