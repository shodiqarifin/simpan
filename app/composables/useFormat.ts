export function useFormat() {
  function fmtRupiah(value: number | string): string {
    const n = typeof value === 'string' ? parseFloat(value) : value
    if (isNaN(n)) return 'Rp 0'
    return 'Rp ' + n.toLocaleString('id-ID', { minimumFractionDigits: 0 })
  }

  function fmtRupiahShort(value: number): string {
    if (value >= 1_000_000) return `Rp ${(value / 1_000_000).toFixed(1)}jt`
    if (value >= 1_000) return `Rp ${(value / 1_000).toFixed(0)}rb`
    return fmtRupiah(value)
  }

  function fmtDate(dateStr: string): string {
    if (!dateStr) return '—'
    const d = new Date(dateStr + (dateStr.length === 10 ? 'T00:00:00' : ''))
    return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })
  }

  function fmtDateShort(dateStr: string): string {
    if (!dateStr) return '—'
    const d = new Date(dateStr + (dateStr.length === 10 ? 'T00:00:00' : ''))
    return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })
  }

  function fmtDateTime(isoStr: string): string {
    if (!isoStr) return '—'
    const d = new Date(isoStr)
    return d.toLocaleDateString('id-ID', {
      day: 'numeric', month: 'short', year: 'numeric',
      hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Jakarta',
    }) + ' WIB'
  }

  function fmtRelative(dateStr: string): string {
    const d = new Date(dateStr + (dateStr.length === 10 ? 'T00:00:00' : ''))
    const now = new Date()
    const diff = Math.floor((now.getTime() - d.getTime()) / 86_400_000)
    if (diff === 0) return 'Hari ini'
    if (diff === 1) return 'Kemarin'
    if (diff < 30) return `${diff} hari lalu`
    if (diff < 365) return `${Math.floor(diff / 30)} bulan lalu`
    return `${Math.floor(diff / 365)} tahun lalu`
  }

  function initials(name: string): string {
    const parts = name.trim().split(' ')
    return parts.length >= 2
      ? ((parts[0]?.[0] ?? '') + (parts[parts.length - 1]?.[0] ?? '')).toUpperCase()
      : name.slice(0, 2).toUpperCase()
  }

  return { fmtRupiah, fmtRupiahShort, fmtDate, fmtDateShort, fmtDateTime, fmtRelative, initials }
}
