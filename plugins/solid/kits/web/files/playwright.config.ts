import { existsSync } from 'node:fs'
import { defineConfig } from '@playwright/test'

// The Chrome or Edge that is already here; without one: npx playwright install chromium
const places = { chrome: ['C:/Program Files/Google/Chrome/Application/chrome.exe', '/Applications/Google Chrome.app', '/usr/bin/google-chrome'], msedge: ['C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '/Applications/Microsoft Edge.app', '/usr/bin/microsoft-edge'] }
const channel = Object.entries(places).find(([, paths]) => paths.some(path => existsSync(path)))?.[0]
const chromium = channel ? undefined : ['/usr/bin/chromium', '/usr/bin/chromium-browser'].find(path => existsSync(path))

export default defineConfig({
  testDir: 'tests',
  testMatch: '*.test.ts',
  fullyParallel: true,
  forbidOnly: true,
  use: { baseURL: 'http://localhost:4173', channel, launchOptions: { executablePath: chromium } },
  webServer: { command: 'node tests/serve.mjs', url: 'http://localhost:4173', reuseExistingServer: false },
})
