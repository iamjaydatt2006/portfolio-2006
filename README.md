# Jaydatt Khodave – Portfolio

Personal portfolio of Jaydatt Khodave, a B.Tech CSE student and software developer from Maharashtra, India. Built with Jekyll and deployed on Cloudflare Pages.

**Live site:** https://jaydatt.pages.dev

![Preview of the portfolio home page](.github/preview.webp)

## Overview

- Profile pages: Home, About, Experience, Skills, Education, Contact, custom 404.
- **Projects** (`/projects/`): data-driven directory with detail pages, search, category and technology filters, related projects.
- **Products** (`/products/`): Jekyll collection with detail pages, search, filters, status badges, related products.
- **Blog** (`/blog/`): articles, pagination, featured and recent lists, categories, tags, author pages, related articles, table of contents, reading time, share links, previous/next links, code copy buttons, Atom feed.
- **Search** (`/search/`): client-side search over articles, projects, products and pages, using the generated `/search.json`.
- SEO: unique metadata, canonical URLs, Open Graph, Twitter cards, JSON-LD, sitemap, robots.txt.
- AI-agent discovery: `/llms.txt`, `/llms-full.txt`, `/agents.md`, `/.well-known/security.txt`.
- No frontend framework, no third-party scripts, fonts and icons are self-hosted or inlined.

## Technology stack

| Area | Tools |
| --- | --- |
| Static site generator | Jekyll 4.4, Liquid, kramdown, Rouge |
| Language | Ruby 3.3, HTML5, SCSS, vanilla JavaScript |
| Plugins | Local generators and filters in `_plugins/` (no extra gems) |
| Fonts and icons | Inter and Instrument Serif (self-hosted), inline SVG icons from `_data/icons.yml` |
| Hosting | Cloudflare Pages through GitHub |
| CI | GitHub Actions: build, site validation, Playwright browser tests |

## Repository structure

```
_config.yml           Site settings, collections, defaults, blog settings
_data/                projects.yml, authors.yml, navigation.yml, skills.yml, icons.yml, ...
_includes/            head, header, footer, cards, filters, pagination, share, JSON-LD partials
_layouts/             default, page, post, blog, archive, product, project
_plugins/             project_pages.rb, blog_pages.rb, portfolio_content.rb
_posts/               Blog articles (Markdown)
_products/            Products (Markdown, one file each)
_sass/ assets/        Design tokens, components, fonts, images, JavaScript
products/ categories/ tags/ search/ projects/   Listing pages
sitemap.xml feed.xml search.json llms.txt llms-full.txt agents.liquid robots.txt .well-known/
scripts/validate_site.rb   Post-build validation
tests/ playwright.config.js package.json   Browser tests
.github/workflows/    CI
_headers              Cloudflare Pages response headers (caching, CSP)
```

## Installation and local development

Requirements: Ruby 3.3 (see `.ruby-version`), Bundler. Node.js 20+ is only needed for the browser tests.

```bash
bundle install
bundle exec jekyll serve --livereload   # http://localhost:4000
```

Canonical URLs and structured data always use `canonical_url` from `_config.yml`, so they stay on the production domain while serving locally. Restart `jekyll serve` after editing `_config.yml`.

## Production build and checks

```bash
JEKYLL_ENV=production bundle exec jekyll build --strict_front_matter --trace
bundle exec ruby scripts/validate_site.rb          # SEO, links, JSON-LD, sitemap, feed, generated pages

npm ci
npx playwright install chromium                    # once (or set CHROME_PATH to an installed Chrome)
npx playwright test                                # responsive layout 320-2560px, axe WCAG 2.2 AA, search, filters, menu, 404
```

`scripts/validate_site.rb` checks every generated page for: one `h1`, `lang`, unique title, description and canonical, canonical matching the page URL, valid JSON-LD, no fake `Review` or `AggregateRating`, image `alt`/`width`/`height` and existing files, working internal links and anchors, `rel="noopener"` on `target="_blank"` links, a `BlogPosting` on every published article (and only on articles), project and product schema, valid sitemap (only canonical, indexable, existing URLs), `robots.txt`, feed, `search.json`, `llms.txt`, `llms-full.txt`, `agents.md`.

## Configuration

Edit `_config.yml` for identity, social links, SEO defaults, `blog.per_page`, `blog.words_per_minute`. Navigation lives in `_data/navigation.yml`. Authors live in `_data/authors.yml`. Design tokens (colors, type, spacing) are CSS custom properties in `_sass/_variables.scss`.

## Blog publishing

Create `_posts/YYYY-MM-DD-slug.md`. The URL becomes `/blog/slug/`.

```yaml
---
layout: post
title: "Example Technical Article"
description: "A detailed explanation of a software engineering concept."   # required, unique, ~70-160 chars
date: 2026-12-28
last_modified_at: 2026-12-28          # optional, shown as "Updated" and used for dateModified and sitemap lastmod
author: Jaydatt Khodave               # must match a name in _data/authors.yml
categories:                           # required, first one is the articleSection
  - Technology
tags:
  - Software Engineering
image: /assets/images/blog/example.webp   # optional hero and social image
image_alt: "Descriptive image text"       # required with image
image_width: 1200                         # required with image (prevents layout shift)
image_height: 630
featured: false                       # up to two featured posts are shown above the list on /blog/
published: true                       # false keeps it out of the build
toc: true                             # table of contents when the article has 3+ h2/h3 headings
canonical_url:                        # only set if the article was first published elsewhere
---
```

Publishing generates the article page, blog listing entry, category and tag pages, author listing, related-article eligibility, `BlogPosting` and `BreadcrumbList` JSON-LD, sitemap entry, Atom feed entry, search index entry and `llms.txt` entry. A future `date` keeps the article unpublished until that day's build. The build fails when `title`, `description`, categories, a valid author, or an image's `image_alt` is missing.

Markdown features: fenced code blocks (highlighted, with a copy button), tables (wrapped so they scroll on small screens), blockquotes, lists, images (use `<figure>` and `<figcaption>` for captions, and add `width` and `height`).

## Product management

Create `_products/product-name.md`. The URL becomes `/products/product-name/`. The Markdown body is the full description.

```yaml
---
title: Example Tool
description: One or two sentences for cards, search results and meta description.   # required
category: Developer Tool                  # required
status: Live                              # required: Live, Beta, In development, ...
featured: true
version: "1.2.0"
released: 2026-03-01
last_modified_at: 2026-06-15              # last updated; drives "Recently updated" and sitemap lastmod
website: https://example.com
demo: https://demo.example.com
repo: https://github.com/iamjaydatt2006/example
docs: https://docs.example.com
license: MIT
pricing:                                  # optional. `price` is only emitted as schema.org Offer when it is set
  label: Free
  price: 0
  currency: INR
technologies: [JavaScript, Cloudflare]
features:
  - First feature
logo: /assets/images/products/example-logo.webp
image: /assets/images/products/example.webp
image_alt: "Example Tool dashboard"
image_width: 1200
image_height: 750
screenshots:
  - { src: /assets/images/products/shot-1.webp, alt: "Settings screen", width: 1200, height: 750 }
schema_type: SoftwareApplication          # or WebApplication
application_category: DeveloperApplication
project: example-slug                     # optional: slug of a related entry in _data/projects.yml
---
```

Schema.org output is `SoftwareApplication` (or `WebApplication`). Prices, ratings, reviews and availability are never generated. `offers` appears only when you provide `pricing.price`. No checkout or payment features exist.

## Project management

Add an entry to `_data/projects.yml`. Required: `slug`, `name`, `category`, `summary`.

```yaml
- slug: example-project
  name: Example Project
  category: Web Application
  featured: true
  status: Live
  summary: Short description for cards and meta description.
  overview: Longer description.
  year: 2026
  start_date: 2026-01-01
  completed_date: 2026-03-01
  updated: 2026-06-15                # last updated, used for sitemap lastmod
  url: https://example.com
  repo: https://github.com/iamjaydatt2006/example
  docs: https://docs.example.com
  release: { version: "1.0.0", date: 2026-03-01, url: https://github.com/iamjaydatt2006/example/releases }
  technologies: [HTML, CSS, JavaScript]
  features: [Feature one]
  challenges: [A hard problem]
  solutions: [How it was solved]
  image: /assets/images/projects/example.webp
  image_alt: Describe the image
  image_width: 1200
  image_height: 750
  screenshots:
    - { src: /assets/images/projects/example-2.webp, alt: "Description", width: 1200, height: 750 }
  schema_type: CreativeWork          # or SoftwareApplication / WebApplication
  application_category: WebApplication
```

Empty fields are hidden. Slugs must be unique, lowercase, hyphenated, and image files must exist, or the build fails.

## SEO architecture

- `_includes/head.html`: title, description, canonical, robots, Open Graph, Twitter card, Atom feed link. A page-specific `image` (with `image_width` and `image_height`) becomes its social image, otherwise `og_image` from `_config.yml` is used.
- `_includes/structured-data.html`: one JSON-LD `@graph` per page. Home: `Person`, `Organization`, `WebSite`, `ProfilePage`. About and author pages: `ProfilePage`. Articles: `BlogPosting`. Projects: `CreativeWork` (or software types). Products: `SoftwareApplication` or `WebApplication`. Inner pages: `BreadcrumbList`. Noindex pages carry none.
- `sitemap.xml` is a Liquid template in the repository root (the `jekyll-sitemap` gem was removed so `lastmod` is honest). `lastmod` appears only where the content has a real date (`date` or `last_modified_at`). Pages marked `noindex`, `sitemap: false` or with a different canonical are excluded.
- Page 2 and later of `/blog/` are linked but not listed in the sitemap. `/search/` is `noindex`.
- No ranking, indexing or rich-result outcome is guaranteed by any of this.

## AI-agent discovery

| Resource | Purpose |
| --- | --- |
| `/llms.txt` | Short summary with links to main pages, projects, products, articles |
| `/llms-full.txt` | Extended index with per-item summaries |
| `/agents.md` | Site structure, endpoints, canonical URL rules, crawling guidance |
| `/feed.xml` | Atom feed (latest 20 articles) |
| `/sitemap.xml`, `/robots.txt`, `/search.json` | Crawl and search data |
| `/.well-known/security.txt` | Security contact; `Expires` is set to one year after each build |

All are generated from the site's data and collections at build time. There is no MCP server or API.

## GitHub Actions

`.github/workflows/jekyll-build.yml` has read-only permissions and no secrets.

1. **build**: bundle install (cached), Jekyll production build with `--strict_front_matter`, `scripts/validate_site.rb`, uploads `_site`.
2. **browser-tests**: Playwright against the built site at 17 viewport widths (320 to 2560px: overflow, clipped content, overlapping controls, distorted images), axe accessibility checks (WCAG 2.2 AA) at 375px and 1280px, menu, search, filtering, article features and the 404 response.

Nothing is deployed from Actions.

## Cloudflare Pages deployment

- Build command: `bundle exec jekyll build`
- Output directory: `_site`
- Environment variable: `JEKYLL_ENV=production`. Ruby version comes from `.ruby-version`.
- Production deploys from `main`. Pull requests get preview deployments.
- `_headers` is copied to the output and sets security headers, a strict Content Security Policy (`'self'` only), and cache rules. If you enable Cloudflare Web Analytics, add `https://static.cloudflareinsights.com` to `script-src` and `https://cloudflareinsights.com` to `connect-src`.
- `/.well-known/` is included explicitly in `_config.yml`.

## Troubleshooting

- **Build stops with a front matter message**: the message names the file and field (for example `_posts/...: front matter 'description' is required`). Fix that field.
- **A post does not appear**: check `published: true` and that `date` is not in the future.
- **`validate_site.rb` reports a duplicate title or description**: give the pages different `description` or `seo_title` values.
- **Search shows nothing locally**: search loads `/search.json`; run through `jekyll serve` or a web server, not `file://`.
- **Browser tests cannot find Chromium**: run `npx playwright install chromium` or set `CHROME_PATH`.
- **Category or tag slug conflict**: two names that slugify to the same URL (for example `C++` and `C`) stop the build. Rename one.

## Limitations

- Only WebP images are provided; AVIF versions are not generated.
- Static pages have no `lastmod` in the sitemap unless you add `last_modified_at` to their front matter.
- Search is a client-side keyword match over a pre-built JSON index. It has no typo tolerance.

## License

See [LICENSE](LICENSE).
