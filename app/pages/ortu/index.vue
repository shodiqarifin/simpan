<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const auth = useAuthStore()
const { fmtRupiah, fmtRelative } = useFormat()

const { data: children, pending } = await useAsyncData('ortu-children', async () => {
  const { data } = await supabase
    .from('parent_students')
    .select(`
      student:students(
        id, full_name, nis, class_id,
        class:classes(name),
        txs:transactions(balance_after, transaction_date)
      )
    `)
    .eq('user_id', auth.profile!.id)

  return (data ?? []).map((ps: any) => {
    const sorted = (ps.student?.txs ?? []).sort(
      (a: any, b: any) => new Date(b.transaction_date).getTime() - new Date(a.transaction_date).getTime()
    )
    return {
      ...ps.student,
      class_name: ps.student?.class?.name ?? '—',
      balance: sorted[0]?.balance_after ?? 0,
      last_transaction_date: sorted[0]?.transaction_date ?? null,
    }
  })
})

// Auto-redirect if only 1 child
if (children.value?.length === 1) {
  await navigateTo(`/ortu/anak/${children.value[0].id}`)
}
</script>

<template>
  <div>
    <UiPageHeader
      :eyebrow="`Halo, ${auth.profile?.full_name}`"
      title="Tabungan Anak Anda"
      :subtitle="`Anda memantau ${children?.length ?? 0} anak.`"
    />

    <div v-if="pending" class="text-sm text-mute py-8">Memuat…</div>

    <UiEmpty v-else-if="!children?.length" icon="users" title="Belum ada anak terdaftar" hint="Hubungi wali kelas untuk menghubungkan akun Anda dengan data siswa." />

    <div v-else class="grid gap-4" style="grid-template-columns: repeat(auto-fill, minmax(min(100%, 320px), 1fr))">
      <NuxtLink
        v-for="child in children"
        :key="child.id"
        :to="`/ortu/anak/${child.id}`"
        class="group bg-surface border border-rule rounded-lg p-5 shadow-sm transition-all duration-200 hover:-translate-y-px hover:border-ink hover:shadow-md"
      >
        <div class="flex items-center gap-3 mb-4">
          <UiAvatar :name="child.full_name" :size="48" />
          <div class="flex-1 min-w-0">
            <p class="font-medium text-ink">{{ child.full_name }}</p>
            <p class="text-xs text-mute">{{ child.class_name }} · NIS {{ child.nis }}</p>
          </div>
          <UiIcon name="chevron-right" :size="16" class="text-mute group-hover:text-ink transition-colors" />
        </div>
        <div class="border-y border-rule py-3 mb-3">
          <p class="text-xs text-mute mb-1">Saldo Saat Ini</p>
          <p class="font-mono text-[26px] sm:text-[36px] font-semibold text-ink leading-none tracking-[-0.01em]">{{ fmtRupiah(child.balance) }}</p>
        </div>
        <p class="text-xs text-mute">
          {{ child.last_transaction_date ? `Transaksi terakhir ${fmtRelative(child.last_transaction_date)}` : 'Belum ada transaksi' }}
        </p>
      </NuxtLink>
    </div>
  </div>
</template>
