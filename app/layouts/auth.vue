<script setup lang="ts">
const bars = Array.from({ length: 100 }, (_, i) => ({
  width: (i + 1) % 8 === 0 ? '5px' : (i + 1) % 3 === 0 ? '3px' : '2px',
  height: `${Math.round(Math.abs(Math.sin((i + 1) * 0.75 + 1.2)) * 22 + 6)}px`,
}))
</script>

<template>
  <main class="grid md:grid-cols-2 min-h-screen font-sans bg-paper">
    <!-- Left Panel (hidden on mobile) -->
    <div class="hidden md:flex flex-col bg-ink text-paper p-8 overflow-hidden relative">
      <!-- Ledger stripe overlay -->
      <div
        class="absolute inset-0 pointer-events-none"
        style="background: repeating-linear-gradient(45deg, rgba(168,80,31,0.04) 0px, rgba(168,80,31,0.04) 1px, transparent 1px, transparent 21px)"
      />

      <div class="relative z-10 flex flex-col h-full">
        <!-- Header -->
        <div class="flex items-start gap-3">
          <UiLogo color="#f5f1e8" />
          <div class="ml-2">
            <div class="text-xs text-paper/60 font-sans">SD Negeri 01 Ujung Negeri</div>
            <div class="text-xs text-paper/35 font-sans">Jl. Besukin No. 4, Ujung Negeri</div>
          </div>
        </div>

        <!-- Quote -->
        <div class="flex-1 flex flex-col justify-center">
          <div class="font-serif text-[4.5rem] text-accent leading-none mb-4 select-none">"</div>
          <p class="font-serif text-[1.75rem] leading-snug text-paper">
            Buku tabungan, kini tanpa kertas yang hilang. Setiap setoran tercatat, setiap saldo terlihat — oleh guru, orang tua, dan kepala sekolah.
          </p>
        </div>

        <!-- Footer -->
        <div>
          <div class="border-t border-paper/15 pt-4 flex justify-between text-[10px] tracking-widest text-paper/40 uppercase font-sans">
            <span>SIMPAN · Pencatatan Tabungan Sekolah</span>
          </div>
          <div class="flex items-end gap-[2px] mt-3 h-8">
            <div
              v-for="(bar, i) in bars"
              :key="i"
              class="bg-paper/25 flex-shrink-0"
              :style="{ width: bar.width, height: bar.height }"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Right Panel -->
    <div class="bg-paper flex flex-col justify-center items-center p-6 md:p-12 min-h-screen overflow-y-auto">
      <slot />
    </div>
  </main>
</template>
