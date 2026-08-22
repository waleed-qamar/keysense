/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        // Carried over verbatim from the desktop app's design tokens so the
        // site and the product read as one thing rather than two.
        canvas: '#0F1115',
        surface: '#171A21',
        raised: '#1E222B',
        inset: '#0B0D11',
        line: { DEFAULT: '#232833', strong: '#323947' },
        ink: { DEFAULT: '#E6E9EF', muted: '#9AA3B2', faint: '#68717F' },
        accent: { DEFAULT: '#7C8CF8', muted: '#2A3054' },
        good: '#4ADE80',
        warn: '#FBBF24',
        bad: '#F87171',
      },
      fontFamily: {
        sans: ['Inter var', 'Inter', 'Segoe UI Variable', 'Segoe UI', 'system-ui', 'sans-serif'],
      },
      maxWidth: { content: '1120px' },
      transitionTimingFunction: {
        // The built-in easings are too weak to feel intentional.
        out: 'cubic-bezier(0.23, 1, 0.32, 1)',
        'in-out': 'cubic-bezier(0.77, 0, 0.175, 1)',
      },
    },
  },
  plugins: [],
};
