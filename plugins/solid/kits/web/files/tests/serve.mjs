import { createReadStream, statSync } from 'node:fs'
import { createServer } from 'node:http'
import { extname, join, normalize } from 'node:path'

/** Shows the finished pages like a web host: node tests/serve.mjs, then http://localhost:4173. Only for trying and testing. */
const types = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.xml': 'application/xml', '.txt': 'text/plain', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.avif': 'image/avif', '.woff2': 'font/woff2', '.ttf': 'font/ttf' }
const root = join(import.meta.dirname, '../.output/public')
const isFile = path => statSync(path, { throwIfNoEntry: false })?.isFile()

createServer((request, response) => {
  const path = join(root, normalize(decodeURIComponent(new URL(request.url, 'http://localhost').pathname)))
  const file = [path, join(path, 'index.html')].find(isFile)
  const found = file ?? join(root, '404.html')
  response.writeHead(file ? 200 : 404, { 'Content-Type': types[extname(found)] ?? 'application/octet-stream' })
  createReadStream(found).on('error', () => response.end()).pipe(response)
}).listen(4173, () => process.stdout.write('http://localhost:4173\n'))
