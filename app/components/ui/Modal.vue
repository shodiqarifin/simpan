<script setup lang="ts">
const props = defineProps<{
  open: boolean
  title?: string
  size?: 'sm' | 'md' | 'lg'
}>()
const emit = defineEmits<{ close: [] }>()

watch(() => props.open, (open) => {
  if (open) {
    document.body.style.overflow = 'hidden'
    document.addEventListener('keydown', onKey)
  } else {
    document.body.style.overflow = ''
    document.removeEventListener('keydown', onKey)
  }
})

function onKey(e: KeyboardEvent) {
  if (e.key === 'Escape') emit('close')
}

onUnmounted(() => {
  document.body.style.overflow = ''
  document.removeEventListener('keydown', onKey)
})

// Pada mobile tidak ada max-width (full width bottom sheet).
// Pada sm ke atas, baru pakai max-width.
const maxW = computed(() => ({
  sm: 'sm:max-w-[400px]',
  md: 'sm:max-w-[480px]',
  lg: 'sm:max-w-[720px]',
}[props.size ?? 'md']))
</script>

<template>
  <Teleport to="body">
    <Transition
      enter-active-class="transition duration-200 ease-out"
      enter-from-class="opacity-0"
      enter-to-class="opacity-100"
      leave-active-class="transition duration-150 ease-in"
      leave-from-class="opacity-100"
      leave-to-class="opacity-0"
    >
      <div
        v-if="open"
        class="fixed inset-0 z-50 flex items-end sm:items-center justify-center sm:p-4 bg-ink/40 backdrop-blur-[4px]"
        @click="emit('close')"
      >
        <Transition
          enter-active-class="transition duration-250 ease-out"
          enter-from-class="translate-y-4 opacity-0"
          enter-to-class="translate-y-0 opacity-100"
        >
          <div
            v-if="open"
            :class="['relative w-full bg-surface shadow-lg overflow-hidden rounded-t-2xl sm:rounded-lg', maxW]"
            @click.stop
          >
            <div class="max-h-[88dvh] sm:max-h-[90vh] overflow-y-auto">
              <div v-if="title" class="flex items-center justify-between px-5 pt-5 pb-4 border-b border-rule">
                <h3 class="font-serif text-[20px] sm:text-[22px] text-ink">{{ title }}</h3>
                <button @click="emit('close')" class="text-mute hover:text-ink transition-colors" aria-label="Tutup">
                  <UiIcon name="x" :size="18" />
                </button>
              </div>
              <div class="p-5">
                <slot />
              </div>
              <div v-if="$slots.footer" class="px-5 pb-6 flex items-center justify-end gap-2 border-t border-rule pt-4">
                <slot name="footer" />
              </div>
            </div>
          </div>
        </Transition>
      </div>
    </Transition>
  </Teleport>
</template>
