import { mkdirSync } from 'node:fs'
import { join } from 'node:path'
import { chromium } from '@playwright/test'
import config from '../playwright.config.ts'

/** Goes through the page like a visitor with a phone, for the solid:customer agent: node tests/visit.mjs <address> ["open /path" | "click <words>" | "type <field>=<text>" | "back" | "again"] …
 *  Every call starts anew, does all steps, says what a visitor sees then, and saves it as build/visit/<number>.png. Only on this computer. */
const say = text => process.stdout.write(`${text}\n`)
const [start, ...steps] = process.argv.slice(2)
if (!start || !['localhost', '127.0.0.1'].includes(new URL(start).hostname)) {
  say('The first word is the address on this computer, like http://localhost:4173')
  process.exit(64)
}
const browser = await chromium.launch({ channel: config.use.channel, ...config.use.launchOptions })
const page = await browser.newPage({ viewport: { width: 375, height: 700 }, hasTouch: true, isMobile: true })
page.setDefaultTimeout(4000)
page.on('pageerror', error => say(`(the page reports a fault: ${error.message})`))
page.on('dialog', (dialog) => { say(`(a message opens: ${dialog.message()})`); dialog.accept() })
const settle = () => page.waitForLoadState('networkidle').catch(() => {}).then(() => page.waitForTimeout(300))
const look = () => page.evaluate(() => `${location.href}|${document.documentElement.outerHTML}|${[...document.querySelectorAll('input, select, textarea')].map(field => `${field.value}${field.checked}`)}|${scrollY}`)
await page.goto(start)
await settle()
let last
for (const step of steps) {
  const [, what, rest] = (step === 'again' ? last : step).match(/^(\w+) ?(.*)$/s)
  const before = await look()
  try {
    if (what === 'open') await page.goto(new URL(rest, start).href)
    else if (what === 'back') await page.goBack()
    else if (what === 'type') {
      const [name, ...text] = rest.split('=')
      await page.getByLabel(name).or(page.getByPlaceholder(name)).first().fill(text.join('='))
    }
    else if (what === 'click') await page.getByRole('button', { name: rest }).or(page.getByRole('link', { name: rest })).or(page.getByLabel(rest)).or(page.getByText(rest)).first().click()
    else throw new Error('unknown step')
    await settle()
    say(`${step}: ${await look() === before ? 'NOTHING HAPPENED that a visitor could see' : 'done'}`)
  }
  catch (error) {
    say(`${step}: NOT POSSIBLE (${error.message.split('\n')[0]})`)
  }
  if (step !== 'again') last = step
}
const picture = `build/visit/${Date.now()}.png`
const project = join(import.meta.dirname, '../..')
mkdirSync(join(project, 'build/visit'), { recursive: true })
await page.screenshot({ path: join(project, picture), fullPage: true })
say(`\nAddress: ${page.url()}\nPicture: ${picture}\nWhat is there:\n${await page.locator('body').ariaSnapshot()}`)
await browser.close()
