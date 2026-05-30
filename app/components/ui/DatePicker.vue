<script setup lang="ts">
const props = defineProps<{
  modelValue: string
  label?: string
  placeholder?: string
}>()
defineEmits<{ 'update:modelValue': [value: string] }>()

const { fmtDateShort } = useFormat()
</script>

<template>
  <div class="relative">
    <div
      :class="[
        'flex items-center gap-2 px-3 py-1.5 border border-rule-strong rounded-md text-sm bg-surface cursor-pointer',
        'hover:border-ink transition-colors select-none',
        modelValue ? 'text-ink' : 'text-mute',
      ]"
    >
      <UiIcon name="calendar" :size="14" class="flex-shrink-0 text-mute" />
      <span>
        <span v-if="label" class="text-mute mr-1">{{ label }}</span>
        {{ modelValue ? fmtDateShort(modelValue) : (placeholder ?? 'Pilih tanggal') }}
      </span>
    </div>
    <!-- Invisible native input overlaid on top — triggers OS date picker on tap -->
    <input
      :value="modelValue"
      @input="$emit('update:modelValue', ($event.target as HTMLInputElement).value)"
      type="date"
      class="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
      style="font-size: 16px"
    />
  </div>
</template>
