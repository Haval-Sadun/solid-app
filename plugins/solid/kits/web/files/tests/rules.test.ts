import { existsSync, globSync, readFileSync } from 'node:fs'
import { expect, test } from '@playwright/test'
import { expectComplete } from './page_checks'
import { accepted } from './project_rules'

/** The project rules a machine can check. Each rule is also shown a bad example, so it can never pass by accident. */
const lines = (source: string, bad: (line: string) => boolean) => source.split('\n').map(line => line.trim()).filter(bad)

const styleErrors = (source: string) => lines(source, line => !/@(container|media)\b/.test(line) && /#[0-9a-fA-F]{3,8}\b(?=[;\s"'),}]|$)|\b(rgba?|hsla?|oklch|color-mix)\(|(?<![\w.-])-?(?!0(?:px|rem|em)\b)[\d.]+(px|rem|em)\b/.test(line.replace(/(href|to|id|url|hash)(=|: *)?["'(][^"')]*["')]/g, '')))
const callErrors = (source: string) => lines(source, line => /(\$fetch|useFetch|useAsyncData|[^.\w]fetch|axios)\s*[(<]/.test(line))
const cleanupErrors = (source: string) => /addEventListener\(|setInterval\(|new (Intersection|Resize|Mutation)Observer|new (WebSocket|EventSource)/.test(source) && !/on(Before)?Unmount(ed)?\(|onScopeDispose\(/.test(source) ? ['starts something that nobody ends: onBeforeUnmount'] : []

function check(rule: string, pattern: string, errors: (source: string) => string[], except: RegExp = /(?!)/) {
  return globSync(pattern).map(file => file.replaceAll('\\', '/')).filter(file => !except.test(file) && !(`${rule} ${file}` in accepted)).flatMap(file => errors(readFileSync(file, 'utf8')).map(error => `${file}: ${error}`))
}

test('rule_styles_live_in_the_theme', () => {
  for (const bad of ['color: #fff;', 'padding: 12px 0;', 'margin: -4px;', 'font-size: 1.5rem', '<p style="gap: 8px">', '<p style="color: #ff0000">', '<path fill="#ff0000" />', '.a { color: #ff0000}', 'background: rgba(0, 0, 0, .5)'])
    expect(styleErrors(bad), bad).toHaveLength(1)
  for (const good of ['color: var(--primary);', 'margin: 0', '@container (min-width: 900px) {', 'width: 100%', '<a href="#top">', '<a href="#add">', '<use href="#fade" />', 'grid-template-columns: 1fr 2fr'])
    expect(styleErrors(good), good).toEqual([])
  expect([...check('styles', 'app/**/*.vue', styleErrors), ...check('styles', 'app/assets/*.css', styleErrors, /theme\.css|main\.css/)]).toEqual([])
})

test('rule_only_composables_call_the_server', () => {
  expect(callErrors('const a = await $fetch(\'/api/slots\')')).toHaveLength(1)
  expect(callErrors('const { slots } = useBookingApi()')).toEqual([])
  expect(check('calls', 'app/**/*.vue', callErrors)).toEqual([])
})

test('rule_what_starts_also_ends', () => {
  expect(cleanupErrors('window.addEventListener(\'scroll\', update)')).toHaveLength(1)
  expect(cleanupErrors('window.addEventListener(\'scroll\', update)\nonBeforeUnmount(() => window.removeEventListener(\'scroll\', update))')).toEqual([])
  expect(check('cleanup', 'app/**/*.{vue,ts}', cleanupErrors)).toEqual([])
})

test('rule_every_page_is_complete_and_has_its_own_title', async ({ page }) => {
  const pages = globSync('.output/public/**/index.html').map(file => `/${file.replaceAll('\\', '/').replace(/^\.output\/public\/|index\.html$/g, '')}`)
  expect(existsSync('.output/public/sitemap.xml')).toBe(true)
  const titles = new Map<string, string>()
  for (const path of pages) {
    await page.goto(path)
    await expectComplete(page)
    const title = await page.title()
    expect(titles.get(title), `${path} has the same title as`).toBeUndefined()
    titles.set(title, path)
  }
  expect(titles.size).toBeGreaterThan(0)
})
