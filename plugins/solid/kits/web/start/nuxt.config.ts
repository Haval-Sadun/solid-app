import { site } from './app/utils/site'

export default defineNuxtConfig({
  modules: ['@nuxt/eslint', '@nuxtjs/sitemap'],
  compatibilityDate: '2026-01-01',
  telemetry: false,
  css: ['~/assets/theme.css', '~/assets/main.css'],
  site: { url: site.url, name: site.name },
  runtimeConfig: { public: { apiBase: '' } },
  app: { head: { htmlAttrs: { lang: site.language }, link: [{ rel: 'icon', href: '/favicon.svg', type: 'image/svg+xml' }] } },
  nitro: { prerender: { crawlLinks: true, routes: ['/'], failOnError: true } },
})
