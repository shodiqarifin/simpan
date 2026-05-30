<script setup lang="ts">
onMounted(() => {
  const el = document.getElementById('__sl')
  if (el) {
    el.style.transition = 'opacity 0.45s ease, transform 0.45s ease'
    el.style.opacity = '0'
    el.style.transform = 'scale(1.015)'
    setTimeout(() => {
      el.remove()
      document.getElementById('__sl-style')?.remove()
    }, 500)
  }
})
</script>

<template>
  <NuxtLoadingIndicator color="#a8501f" :height="2" :throttle="0" />
  <NuxtLayout>
    <NuxtPage />
  </NuxtLayout>
</template>
