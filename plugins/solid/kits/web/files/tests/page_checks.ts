import { readFileSync } from 'node:fs'
import { AxeBuilder } from '@axe-core/playwright'
import { expect, test, type Page } from '@playwright/test'
import { allowedHosts } from './project_rules'

const widths = { phone: { width: 360, height: 640 }, desktop: { width: 1280, height: 800 } }
const pictures = process.env.PICTURES?.toLowerCase().split(' ')

/** The looks to test: dark only when the theme has one. */
const looks = (readFileSync('app/assets/theme.css', 'utf8').includes('prefers-color-scheme: dark') ? ['light', 'dark'] : ['light']) as ('light' | 'dark')[]

/**
 * Opens a page on a phone and on a computer: complete, readable, usable by keyboard and screen reader, found by search engines, asks no stranger.
 * `name` is the one in design/preview.html without width and look: checkPage('s01', '/'), checkPage('s02_error', '/contact', async page => { … }).
 * `prepare` brings the page into the state; it runs after the page has opened. `before` runs earlier, e.g. for page.route.
 */
export function checkPage(name: string, path: string, prepare?: (page: Page) => Promise<void>, before?: (page: Page) => Promise<void>) {
  if (pictures && !pictures.some(screen => `${name}_`.startsWith(screen === 's' ? 's' : `${screen}_`)))
    return
  for (const [width, viewport] of Object.entries(widths)) {
    for (const look of looks) {
      test(`page_${name}_${width}_${look}`, async ({ page, baseURL }) => {
        const strangers: string[] = [], errors: string[] = []
        const notFound = path === '/404.html' // the one page where Nuxt reports "not found" on purpose
        page.on('request', (request) => {
          const { origin, host, protocol } = new URL(request.url())
          if (protocol.startsWith('http') && origin !== baseURL && !allowedHosts.includes(host))
            strangers.push(request.url())
        })
        page.on('pageerror', error => errors.push(error.message))
        page.on('console', (message) => {
          if (message.type() === 'error' && !message.text().startsWith('Failed to load resource') && !(notFound && message.text().includes('NUXT_E1005')))
            errors.push(message.text())
        })
        await page.setViewportSize(viewport)
        await page.emulateMedia({ colorScheme: look, reducedMotion: 'reduce' })
        await before?.(page)
        const response = await page.goto(path, { waitUntil: 'networkidle' })
        expect(response?.ok(), `${path} answers`).toBe(true)
        await prepare?.(page)
        await page.evaluate(() => document.fonts.ready)
        if (pictures) {
          await page.screenshot({ path: `../build/look/app/${name}_${width}_${look}.png`, fullPage: true, animations: 'disabled' })
          return
        }

        // Nuxt shows its error page and says nothing in the console.
        const crash = await page.evaluate(() => (window as { useNuxtApp?: () => { payload: { error?: { message?: string } } } }).useNuxtApp?.().payload.error?.message)
        expect([...errors, ...crash && !notFound ? [crash] : []], 'errors in the page').toEqual([])
        expect.soft(strangers, 'asks other addresses without a click (privacy)').toEqual([])
        await expectComplete(page)
        const { violations } = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze()
        expect.soft(violations.map(({ id, nodes }) => `${id}: ${nodes.map(node => node.target).join(', ')}`), 'usable for everybody').toEqual([])
        // 320 wide = a small phone, or a computer at 400 % zoom.
        await page.setViewportSize({ width: 320, height: 640 })
        expect.soft(await page.evaluate(() => document.documentElement.scrollWidth), 'nothing sticks out to the side at a width of 320').toBeLessThanOrEqual(320)
      })
    }
  }
}

/** What search engines and shared links need. */
export async function expectComplete(page: Page) {
  const found = await page.evaluate(() => ({
    title: document.title.trim(),
    description: document.querySelector('meta[name=description]')?.getAttribute('content')?.trim() ?? '',
    canonical: document.querySelector('link[rel=canonical]')?.getAttribute('href') ?? '',
    headings: document.querySelectorAll('h1').length,
    unsized: [...document.images].filter(image => !image.getAttribute('width') || !image.getAttribute('height')).map(image => image.src),
    broken: [...document.images].filter(image => image.complete && !image.naturalWidth).map(image => image.src),
  }))
  expect.soft(found.title, 'the page has a title').not.toBe('')
  expect.soft(found.description, 'the page has a description').not.toBe('')
  expect.soft(found.canonical, 'the page names its address').toMatch(/^https:\/\//)
  expect.soft(found.headings, 'exactly one h1').toBe(1)
  expect.soft(found.unsized, 'pictures have width and height, else the page jumps').toEqual([])
  expect.soft(found.broken, 'pictures that cannot be loaded').toEqual([])
}
