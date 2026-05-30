<script setup lang="ts">
const auth = useAuthStore()
const route = useRoute()
const mobileNav = ref(false)
watch(() => route.path, () => { mobileNav.value = false })
</script>

<template>
  <div class="flex min-h-screen bg-paper font-sans">
    <LayoutSidebar v-if="auth.profile" :user="auth.profile" />
    <LayoutMobileDrawer v-if="mobileNav && auth.profile" :user="auth.profile" @close="mobileNav = false" />
    <div class="flex-1 flex flex-col min-w-0">
      <LayoutMobileHead @open="mobileNav = true" />
      <main class="flex-1 px-4 py-5 md:px-12 md:py-9 pb-16">
        <slot />
      </main>
    </div>
    <UiToast />
  </div>
</template>
