// Is the website online really the new one? node deploy/look.mjs <https address> <finished folder>. Kit file, replaced by updates.
import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

const [address, folder] = process.argv.slice(2)
const wait = ms => new Promise(done => setTimeout(done, ms))
const get = path => fetch(`${address}${path}${path.includes('?') ? '&' : '?'}look=${Date.now()}`, { signal: AbortSignal.timeout(20_000) }).catch(error => ({ status: error.cause?.code ?? error.name, text: async () => '' }))
const wanted = readFileSync(join(folder, 'version.txt'), 'utf8').trim()
const faults = []

const rounds = Number(process.env.LOOK_ROUNDS ?? 12)
for (let round = 0; round < rounds; round++) { // the net of a provider needs a moment
  if ((await (await get('/version.txt')).text()).trim() === wanted) break
  if (round === rounds - 1) faults.push(`the new version did not arrive: ${wanted}`)
  else await wait(Number(process.env.LOOK_WAIT ?? 5000))
}
const pages = readdirSync(folder, { recursive: true }).map(String).map(path => path.replaceAll('\\', '/')).filter(path => path.endsWith('index.html'))
for (const page of pages) {
  const answer = await get(`/${page.slice(0, -'index.html'.length)}`)
  const title = text => /<title>([^<]*)/.exec(text)?.[1]
  if (answer.status !== 200) faults.push(`/${page}: ${answer.status}`)
  else if (title(await answer.text()) !== title(readFileSync(join(folder, page), 'utf8'))) faults.push(`/${page}: another page`)
}
const missing = await get(`/not-there-${Date.now()}/`)
if (missing.status !== 404) faults.push(`a page that doesn't exist answers ${missing.status}, not 404`)
if (address.startsWith('https://')) {
  const open = await fetch(address.replace('https:', 'http:'), { redirect: 'manual', signal: AbortSignal.timeout(20_000) }).catch(() => undefined)
  if (open && open.status < 300) faults.push('without https:// it answers too: switch on "always HTTPS" at the host')
}
process.stdout.write(faults.length ? `NOT RIGHT at ${address}:\n${faults.join('\n')}\n` : `${address}: ${pages.length} pages, all new\n`)
process.exitCode = faults.length ? 1 : 0
