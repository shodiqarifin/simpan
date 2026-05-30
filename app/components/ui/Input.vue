<script setup lang="ts">
const props = defineProps<{
  modelValue?: string | number
  type?: string
  placeholder?: string
  icon?: string
  disabled?: boolean
  maxlength?: number
  inputmode?: string
  autocomplete?: string
  readonly?: boolean
  class?: string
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
  <div class="relative">
    <span v-if="icon" class="absolute left-3 top-1/2 -translate-y-1/2 text-mute pointer-events-none">
      <UiIcon :name="icon" :size="15" />
    </span>
    <input
      :id="fieldId"
      :name="name ?? fieldId"
      :aria-label="ariaLabel"
      :value="modelValue"
      :type="type ?? 'text'"
      :placeholder="placeholder"
      :disabled="disabled"
      :maxlength="maxlength"
      :inputmode="(inputmode as any)"
      :autocomplete="autocomplete"
      :readonly="readonly"
      @input="$emit('update:modelValue', ($event.target as HTMLInputElement).value)"
      :class="[
        'w-full py-[10px] border border-rule-strong bg-surface text-sm text-ink placeholder:text-mute/60 rounded-md transition-all',
        'focus:outline-none focus:border-ink focus:shadow-[0_0_0_3px_rgba(22,21,18,0.08)]',
        'disabled:opacity-50 disabled:cursor-not-allowed',
        icon ? 'pl-9 pr-3' : 'px-3',
        $props.class,
      ]"
    />
  </div>
</template>
