<script setup lang="ts">
definePageMeta({ layout: 'default' })

const auth = useAuthStore()
const store = useClassesStore()
const { fmtRupiah } = useFormat()

if (auth.profile) await store.fetchMyClasses(auth.profile.id)
</script>

<template>
  <div>
    <UiPageHeader
      :eyebrow="`Selamat datang, ${auth.profile?.full_name}`"
      title="Kelas yang Anda Pegang"
      subtitle="Pilih kelas untuk mencatat setoran atau penarikan."
    />

    <UiEmpty
      v-if="!store.myItems.length"
      icon="school"
      title="Anda belum memegang kelas"
      hint="Hubungi admin sekolah untuk di-assign ke kelas."
    />

    <div v-else class="grid gap-4" style="grid-template-columns: repeat(auto-fill, minmax(min(100%, 280px), 1fr))">
      <NuxtLink
        v-for="cls in store.myItems"
        :key="cls.id"
        :to="`/guru/kelas/${cls.id}`"
        class="group bg-surface border border-rule rounded-lg p-6 shadow-sm transition-all duration-200 hover:-translate-y-px hover:border-ink hover:shadow-md relative overflow-hidden"
      >
        <div class="absolute left-0 top-0 bottom-0 w-[3px] bg-accent opacity-0 group-hover:opacity-100 transition-opacity" />
        <p class="text-eyebrow text-mute uppercase tracking-widest mb-2">Tingkat {{ cls.grade }}</p>
        <p class="font-serif text-[26px] md:text-[36px] leading-none text-ink mb-4">{{ cls.name }}</p>
        <div class="grid grid-cols-2 gap-4 pt-4 border-t border-rule">
          <div>
            <p class="text-xs text-mute mb-0.5">Total Tabungan</p>
            <p class="font-mono text-[18px] font-semibold text-ink">{{ fmtRupiah(cls.total_balance ?? 0) }}</p>
          </div>
          <div>
            <p class="text-xs text-mute mb-0.5">Jumlah Siswa</p>
            <p class="font-serif text-[20px] text-ink">{{ cls.student_count }} <span class="text-sm text-mute font-sans">siswa</span></p>
          </div>
        </div>
      </NuxtLink>
    </div>
  </div>
</template>
