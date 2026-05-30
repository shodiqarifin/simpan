export default defineNuxtConfig({
  compatibilityDate: '2025-07-15',
  ssr: false,
  devtools: { enabled: true },
  modules: ['@pinia/nuxt', '@nuxtjs/tailwindcss', '@nuxtjs/supabase'],
  app: {
    head: {
      htmlAttrs: { lang: 'id', style: 'overflow-x: clip' },
      title: 'SIMPAN — Pencatatan Tabungan Sekolah',
      link: [
        { rel: 'preconnect', href: 'https://fonts.googleapis.com' },
        { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: '' },
        {
          rel: 'stylesheet',
          href: 'https://fonts.googleapis.com/css2?family=Instrument+Serif:ital@0;1&family=Plus+Jakarta+Sans:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600&display=swap'
        }
      ],
      script: [
        {
          // Static loader that appears before Vue loads (SPA mode — no SSR)
          innerHTML: `(function () {
  var s = document.createElement('style')
  s.id = '__sl-style'
  s.textContent = '#__sl{position:fixed;inset:0;z-index:9999;background:#f5f1e8;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:20px}.__slb{flex-shrink:0;background:rgba(22,21,18,.3);animation:__slba 1.4s ease-in-out infinite}@keyframes __slba{0%,100%{opacity:.15;transform:scaleY(.75)}50%{opacity:.65;transform:scaleY(1)}}'
  document.head.appendChild(s)
  var bars = ''
  for (var i = 0; i < 40; i++) {
    var w = (i + 1) % 8 === 0 ? '5px' : (i + 1) % 3 === 0 ? '3px' : '2px'
    var h = Math.round(Math.abs(Math.sin((i + 1) * 0.75 + 1.2)) * 22 + 6) + 'px'
    var d = ((i * 40) % 900) + 'ms'
    bars += '<div class="__slb" style="width:' + w + ';height:' + h + ';animation-delay:' + d + '"></div>'
  }
  var el = document.createElement('div')
  el.id = '__sl'
  el.innerHTML =
    '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#161512" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"></path></svg>' +
    '<span style="font-family:system-ui,sans-serif;font-size:13px;font-weight:700;letter-spacing:.15em;text-transform:uppercase;color:#161512">SIMPAN</span>' +
    '<div style="display:flex;align-items:flex-end;gap:2px;height:32px">' + bars + '</div>' +
    '<span style="font-family:system-ui,sans-serif;font-size:10px;letter-spacing:.15em;text-transform:uppercase;color:rgba(122,117,106,.7)">Memuat</span>'
  document.body.appendChild(el)
})()`,
          tagPosition: 'bodyOpen',
        },
      ],
    }
  },
  supabase: {
    redirectOptions: {
      login: '/login',
      callback: '/dashboard',
      exclude: ['/akses/**', '/login'],
    },
  },
})
