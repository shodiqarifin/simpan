<template>
  <div class="min-h-screen bg-paper font-sans">
    <header class="flex items-center justify-between px-6 py-4 border-b border-rule bg-surface">
      <UiLogo />
      <NuxtLink to="/login" class="text-sm text-mute hover:text-ink transition-colors">Masuk</NuxtLink>
    </header>
    <main class="max-w-[1080px] mx-auto px-4 py-8">
      <slot />
    </main>
  </div>
</template>
