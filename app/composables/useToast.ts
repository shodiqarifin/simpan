interface Toast {
  id: string
  message: string
  tone: 'ink' | 'accent'
}

const toasts = ref<Toast[]>([])

export function useToast() {
  function push(message: string, tone: 'ink' | 'accent' = 'ink') {
    const id = Math.random().toString(36).slice(2)
    toasts.value.push({ id, message, tone })
    setTimeout(() => {
      toasts.value = toasts.value.filter(t => t.id !== id)
    }, 3500)
  }

  return { toasts, push }
}
