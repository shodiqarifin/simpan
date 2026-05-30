import type { Config } from 'tailwindcss'

export default {
  content: [
    './app/components/**/*.{vue,js,ts}',
    './app/pages/**/*.vue',
    './app/layouts/**/*.vue',
    './app/app.vue',
  ],
  theme: {
    extend: {
      colors: {
        ink: { DEFAULT: '#161512', 2: '#2a2823' },
        paper: { DEFAULT: '#f5f1e8', 2: '#efeadd', 3: '#e7e0d0' },
        surface: '#fbf8f1',
        mute: { DEFAULT: '#7a756a', 2: '#a39e92' },
        accent: {
          DEFAULT: '#a8501f',
          2: '#8e421a',
          soft: 'rgba(168, 80, 31, 0.08)',
          'soft-2': 'rgba(168, 80, 31, 0.14)',
        },
        danger: '#6b1e1e',
        'warn-bg': '#f6ecd9',
        rule: {
          DEFAULT: 'rgba(22, 21, 18, 0.08)',
          strong: 'rgba(22, 21, 18, 0.18)',
        },
      },
      fontFamily: {
        sans: ['"Plus Jakarta Sans"', 'system-ui', '-apple-system', 'sans-serif'],
        serif: ['"Instrument Serif"', '"Times New Roman"', 'serif'],
        mono: ['"JetBrains Mono"', 'ui-monospace', 'monospace'],
      },
      borderRadius: {
        DEFAULT: '10px',
        sm: '6px',
        md: '10px',
        lg: '14px',
        xl: '20px',
      },
      boxShadow: {
        sm: '0 1px 2px rgba(22, 21, 18, 0.04)',
        md: '0 4px 14px -8px rgba(22, 21, 18, 0.18), 0 1px 0 rgba(22, 21, 18, 0.03)',
        lg: '0 20px 50px -20px rgba(22, 21, 18, 0.25)',
      },
      fontSize: {
        eyebrow: ['11px', { lineHeight: '1.4', letterSpacing: '0.1em', fontWeight: '600' }],
      },
    },
  },
} satisfies Config
