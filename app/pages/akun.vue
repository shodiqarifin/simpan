<script setup lang="ts">
definePageMeta({ layout: 'default' })

const supabase = useSupabaseClient()
const { push } = useToast()

const form = reactive({ password: '', confirm: '' })
const error = ref('')
const saving = ref(false)

async function save() {
  error.value = ''
  if (!form.password || !form.confirm) {
    error.value = 'Semua kolom harus diisi.'
    return
  }
  if (form.password.length < 8) {
    error.value = 'Kata sandi minimal 8 karakter.'
    return
  }
  if (form.password !== form.confirm) {
    error.value = 'Konfirmasi kata sandi tidak cocok.'
    return
  }
  saving.value = true
  try {
    const { error: err } = await supabase.auth.updateUser({ password: form.password })
    if (err) throw err
    form.password = ''
    form.confirm = ''
    push('Kata sandi berhasil diperbarui.', 'accent')
  } catch (e: any) {
    error.value = e?.message ?? 'Terjadi kesalahan.'
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <div>
    <UiPageHeader
      eyebrow="AKUN SAYA"
      title="Pengaturan Akun"
      subtitle="Kelola kata sandi akun Anda."
    />

    <div class="max-w-md">
      <UiCard>
        <h2 class="font-serif text-[22px] text-ink mb-4">Ubah Kata Sandi</h2>
        <form @submit.prevent="save" class="space-y-4">
          <UiAlert v-if="error" tone="warn">{{ error }}</UiAlert>
          <UiField label="Kata Sandi Baru" required>
            <UiInput
              v-model="form.password"
              type="password"
              placeholder="Minimal 8 karakter"
              autocomplete="new-password"
              :disabled="saving"
            />
          </UiField>
          <UiField label="Konfirmasi Kata Sandi" required>
            <UiInput
              v-model="form.confirm"
              type="password"
              placeholder="Ulangi kata sandi baru"
              autocomplete="new-password"
              :disabled="saving"
            />
          </UiField>
          <UiBtn type="submit" :loading="saving" :disabled="saving">
            Simpan Perubahan
          </UiBtn>
        </form>
      </UiCard>
    </div>
  </div>
</template>
