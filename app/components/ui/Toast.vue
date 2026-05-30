<script setup lang="ts">
const { toasts } = useToast()
</script>

<template>
  <div class="fixed bottom-5 right-5 z-[100] flex flex-col gap-2 pointer-events-none">
    <TransitionGroup
      enter-active-class="transition duration-250 ease-out"
      enter-from-class="opacity-0 translate-x-4"
      enter-to-class="opacity-100 translate-x-0"
      leave-active-class="transition duration-200 ease-in"
      leave-from-class="opacity-100"
      leave-to-class="opacity-0"
    >
      <div
        v-for="t in toasts"
        :key="t.id"
        :class="[
          'flex items-center gap-2 px-4 py-3 rounded-md shadow-lg text-sm font-medium pointer-events-auto',
          t.tone === 'accent' ? 'bg-accent text-white' : 'bg-ink text-paper',
        ]"
      >
        <UiIcon :name="t.tone === 'accent' ? 'check' : 'info'" :size="15" />
        {{ t.message }}
      </div>
    </TransitionGroup>
  </div>
</template>
