<script setup lang="ts">
definePageMeta({ layout: 'default' })

const route = useRoute()
const classId = computed(() => route.params.id as string)

const classesStore = useClassesStore()
const studentsStore = useStudentsStore()
const txStore = useTransactionsStore()
const { fmtRupiah, fmtRelative } = useFormat()

await Promise.all([
  classesStore.fetchAll(),
  studentsStore.fetchByClass(classId.value),
])

const cls = computed(() => classesStore.byId(classId.value))

const search = ref('')
const sort = ref<'nama' | 'saldo' | 'aktivitas'>('nama')

const sorted = computed(() => {
  let list = studentsStore.items.filter(s =>
    s.full_name.toLowerCase().includes(search.value.toLowerCase()) ||
    s.nis.includes(search.value)
  )
  if (sort.value === 'saldo') list = [...list].sort((a, b) => (b.balance ?? 0) - (a.balance ?? 0))
  else if (sort.value === 'aktivitas') list = [...list].sort((a, b) => {
    if (!a.last_transaction_date) return 1
    if (!b.last_transaction_date) return -1
    return new Date(b.last_transaction_date).getTime() - new Date(a.last_transaction_date).getTime()
  })
  else list = [...list].sort((a, b) => a.full_name.localeCompare(b.full_name))
  return list
})

const totalBalance = computed(() => studentsStore.items.reduce((s, st) => s + (st.balance ?? 0), 0))
const avgBalance = computed(() => studentsStore.items.length ? totalBalance.value / studentsStore.items.length : 0)
</script>

<template>
  <div>
    <UiBackLink to="/guru" label="Semua kelas saya" />
    <UiPageHeader
      eyebrow="KELAS"
      :title="cls?.name ?? '…'"
      :subtitle="`${studentsStore.items.length} siswa · ${cls?.teacher_name ?? ''}`"
    >
      <template #actions>
        <UiBtn variant="ghost" icon="chart" @click="navigateTo(`/guru/kelas/${classId}/rekap`)">
          Rekap & Export
        </UiBtn>
      </template>
    </UiPageHeader>

    <!-- Stats -->
    <div class="grid grid-cols-2 md:grid-cols-4 gap-3 mb-6">
      <UiStat label="Total Tabungan Kelas" :value="fmtRupiah(totalBalance)" accent />
      <UiStat label="Siswa Terdaftar" :value="String(studentsStore.items.length)" />
      <UiStat label="Rata-rata Saldo" :value="fmtRupiah(avgBalance)" />
      <UiStat label="Kelas" :value="cls?.name ?? '—'" />
    </div>

    <!-- Toolbar -->
    <div class="flex flex-wrap gap-3 mb-4 items-center">
      <UiInput v-model="search" icon="search" placeholder="Cari nama atau NIS…" class="flex-1 min-w-48" aria-label="Cari siswa" />
      <div class="flex border border-rule-strong rounded-md overflow-hidden text-sm">
        <button v-for="s in [{ v: 'nama', l: 'Nama' }, { v: 'saldo', l: 'Saldo' }, { v: 'aktivitas', l: 'Aktivitas' }]" :key="s.v"
          @click="sort = s.v as any"
          :class="['px-3 py-1.5 font-medium transition-colors', sort === s.v ? 'bg-ink text-paper' : 'text-mute hover:text-ink']">
          {{ s.l }}
        </button>
      </div>
    </div>

    <UiEmpty v-if="!sorted.length" icon="users" title="Tidak ada siswa" :hint="search ? 'Coba kata kunci lain.' : 'Belum ada siswa di kelas ini.'" />

    <UiCard v-else class="!p-0 overflow-hidden">
      <NuxtLink
        v-for="s in sorted"
        :key="s.id"
        :to="`/guru/kelas/${classId}/siswa/${s.id}`"
        class="flex items-center gap-3 px-5 py-3.5 border-b border-rule last:border-0 hover:bg-paper-2/50 transition-colors"
      >
        <UiAvatar :name="s.full_name" :size="40" />
        <div class="flex-1 min-w-0">
          <p class="font-medium text-ink truncate">{{ s.full_name }}</p>
          <p class="text-xs text-mute">
            <span class="font-mono">{{ s.nis }}</span>
            <span v-if="s.last_transaction_date"> · Transaksi terakhir {{ fmtRelative(s.last_transaction_date) }}</span>
          </p>
        </div>
        <div class="text-right flex-shrink-0">
          <p class="font-mono text-[16px] font-semibold text-ink">{{ fmtRupiah(s.balance ?? 0) }}</p>
        </div>
        <UiIcon name="chevron-right" :size="15" class="text-mute" />
      </NuxtLink>
    </UiCard>
  </div>
</template>
