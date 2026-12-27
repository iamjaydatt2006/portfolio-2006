const { test, expect } = require('@playwright/test');
const AxeBuilder = require('@axe-core/playwright').default;
const fs = require('fs');

// Public pages to exercise: every URL in the generated sitemap plus utility pages.
const sitemap = fs.readFileSync('_site/sitemap.xml', 'utf8');
const urls = [...sitemap.matchAll(/<loc>https:\/\/[^/]+(\/[^<]*)<\/loc>/g)].map((m) => m[1]);
const pages = [...new Set([...urls, '/search/', '/404.html'])];

const widths = [320, 360, 375, 390, 414, 430, 480, 600, 768, 820, 1024, 1280, 1366, 1440, 1600, 1920, 2560];

for (const width of widths) {
  test.describe(`layout at ${width}px`, () => {
    test.use({ viewport: { width, height: width < 600 ? 800 : 900 } });

    test('no horizontal overflow, clipped content or overlapping controls', async ({ page }) => {
      const problems = [];
      for (const url of pages) {
        await page.goto(url);
        await page.evaluate(() => document.fonts.ready);
        const result = await page.evaluate(() => {
          const out = [];
          const vw = document.documentElement.clientWidth;
          if (document.documentElement.scrollWidth > vw) out.push(`page scrolls horizontally (${document.documentElement.scrollWidth} > ${vw})`);

          // Elements poking outside the viewport, ignoring those inside a scroll container.
          const scrollable = (el) => {
            for (let p = el.parentElement; p; p = p.parentElement) {
              const o = getComputedStyle(p).overflowX;
              if (o === 'auto' || o === 'scroll' || o === 'hidden' || o === 'clip') return true;
            }
            return false;
          };
          document.querySelectorAll('body *').forEach((el) => {
            const r = el.getBoundingClientRect();
            if (!r.width || !r.height) return;
            const cs = getComputedStyle(el);
            if (cs.position === 'fixed' || cs.visibility === 'hidden' || el.closest('.sr-only, [hidden], .skip-link')) return;
            if (el.tagName === 'svg' || el.closest('svg')) return;
            if ((r.right > vw + 1 || r.left < -1) && !scrollable(el)) out.push(`<${el.tagName.toLowerCase()} class="${el.className}"> exceeds viewport (${Math.round(r.left)}..${Math.round(r.right)})`);
          });

          // Overlap between interactive controls that are not nested in each other.
          const controls = [...document.querySelectorAll('a[href], button, input, select, summary')].filter((el) => {
            const r = el.getBoundingClientRect();
            return r.width > 0 && r.height > 0 && getComputedStyle(el).display !== 'inline' && !el.closest('[hidden], .sr-only, .skip-link');
          });
          for (let i = 0; i < controls.length; i++) {
            const a = controls[i].getBoundingClientRect();
            for (let j = i + 1; j < controls.length; j++) {
              if (controls[i].contains(controls[j]) || controls[j].contains(controls[i])) continue;
              const b = controls[j].getBoundingClientRect();
              const w = Math.min(a.right, b.right) - Math.max(a.left, b.left);
              const h = Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top);
              if (w > 2 && h > 2) out.push(`controls overlap: "${controls[i].textContent.trim().slice(0, 30)}" and "${controls[j].textContent.trim().slice(0, 30)}"`);
            }
          }

          // Images keep their aspect ratio.
          document.querySelectorAll('img').forEach((img) => {
            if (!img.complete || !img.naturalWidth || img.closest('.project__media, .post-card__media')) return;
            const rendered = img.clientWidth / img.clientHeight;
            const natural = img.naturalWidth / img.naturalHeight;
            if (Math.abs(rendered - natural) / natural > 0.03) out.push(`distorted image ${img.getAttribute('src')}`);
          });
          return out;
        });
        result.forEach((r) => problems.push(`${url}: ${r}`));
      }
      expect(problems, problems.join('\n')).toEqual([]);
    });
  });
}

test.describe('accessibility (axe, WCAG 2.2 AA)', () => {
  for (const width of [375, 1280]) {
    test(`no violations at ${width}px`, async ({ page }) => {
      await page.setViewportSize({ width, height: 900 });
      const problems = [];
      for (const url of pages) {
        await page.goto(url);
        const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
        results.violations.forEach((v) => problems.push(`${url}: ${v.id} (${v.nodes.length}) ${v.nodes[0].target.join(' ')}`));
      }
      expect(problems, problems.join('\n')).toEqual([]);
    });
  }
});

test.describe('behaviour', () => {
  test('mobile menu opens, closes with Escape and keeps focus on the toggle', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 800 });
    await page.goto('/');
    const toggle = page.locator('.nav-toggle');
    await expect(toggle).toBeVisible();
    await expect(page.locator('#site-nav')).toBeHidden();
    await toggle.click();
    await expect(toggle).toHaveAttribute('aria-expanded', 'true');
    await expect(page.getByRole('link', { name: 'Blog', exact: true }).first()).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(toggle).toHaveAttribute('aria-expanded', 'false');
    await expect(toggle).toBeFocused();
  });

  test('desktop navigation lists every section', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    for (const name of ['About', 'Experience', 'Skills', 'Projects', 'Products', 'Blog', 'Contact']) {
      await expect(page.locator('.site-nav').getByRole('link', { name, exact: true })).toBeVisible();
    }
    await expect(page.locator('.nav-toggle')).toBeHidden();
  });

  test('site search finds articles, products and projects and links to real pages', async ({ page, request }) => {
    await page.goto('/search/?q=jekyll');
    const results = page.locator('.search-result a');
    await expect(results.first()).toBeVisible();
    for (const href of await results.evaluateAll((els) => els.map((e) => e.getAttribute('href')))) {
      expect((await request.get(href)).status()).toBe(200);
    }
    await page.fill('#q', 'track pe');
    await expect(page.locator('.search-result__kind', { hasText: 'Product' })).toBeVisible();
    await page.fill('#q', 'zzzxqnothing');
    await expect(page.locator('[data-search-status]')).toContainText('No results');
  });

  test('project filtering narrows the list and reports the count', async ({ page }) => {
    await page.goto('/projects/');
    const items = page.locator('[data-filter-items] > li:visible');
    const before = await items.count();
    await page.fill('[data-filter-search]', 'news');
    expect(await items.count()).toBeLessThan(before);
    await expect(page.locator('[data-filter-status]')).toContainText('shown');
    await page.fill('[data-filter-search]', 'qqqq');
    await expect(page.locator('[data-filter-empty]')).toBeVisible();
  });

  test('article page has table of contents, share links and code copy', async ({ page, context }) => {
    await context.grantPermissions(['clipboard-read', 'clipboard-write']);
    // Uses the sample article that ships with the site (it has headings and a code block).
    await page.goto('/blog/how-this-portfolio-is-built/');
    await expect(page.locator('h1')).toBeVisible();
    await expect(page.locator('.toc a').first()).toBeVisible();
    await expect(page.locator('.share a').first()).toBeVisible();
    const copy = page.locator('.code-copy').first();
    await copy.click();
    await expect(copy).toHaveText('Copied');
  });

  test('unknown URLs return the custom 404 page with status 404', async ({ request }) => {
    const response = await request.get('/this-page-does-not-exist/');
    expect(response.status()).toBe(404);
    expect(await response.text()).toContain('Page not found');
  });
});
