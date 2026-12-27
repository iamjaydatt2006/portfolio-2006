const { defineConfig } = require('@playwright/test');

// Set CHROME_PATH to use an installed Chrome instead of the downloaded Chromium.
module.exports = defineConfig({
  testDir: 'tests',
  timeout: 60000,
  fullyParallel: true,
  reporter: [['list']],
  use: {
    baseURL: 'http://localhost:4173',
    launchOptions: process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : {}
  },
  webServer: {
    command: 'node tests/serve.js _site 4173',
    url: 'http://localhost:4173/',
    reuseExistingServer: true
  }
});
