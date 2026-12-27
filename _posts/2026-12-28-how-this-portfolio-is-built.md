---
layout: post
title: "How this portfolio is built with Jekyll and Cloudflare Pages"
description: "A look at the architecture behind this portfolio: Jekyll collections, data files, build-time validation and static hosting on Cloudflare Pages."
date: 2026-12-28
last_modified_at: 2026-12-28
author: Jaydatt Khodave
categories:
  - Web Development
tags:
  - Jekyll
  - Cloudflare Pages
  - Static Sites
featured: false
published: true
toc: true
canonical_url:
---
This portfolio is a static site. There is no database and no server-side code, so every page is a plain HTML file generated once at build time. This article explains the main decisions and how content is kept easy to maintain.

## Why a static site generator

A portfolio changes rarely and is read far more often than it is edited. Pre-rendered pages load quickly, cost nothing to run and have very few moving parts to secure. [Jekyll](https://jekyllrb.com/) fits that well: content is Markdown and YAML, layouts are plain HTML with Liquid, and styles are compiled from SCSS.

## Content lives in files, not templates

Adding content never requires editing HTML. Each content type has one place to live:

| Content | Where it lives | What gets generated |
| --- | --- | --- |
| Blog articles | `_posts/` | Article page, blog listing entry, category and tag pages, feed entry |
| Products | `_products/` | Product card and product detail page |
| Projects | `_data/projects.yml` | Project card and project detail page |

Projects use a small Jekyll plugin that reads the data file and creates one page per entry. The plugin also stops the build with a clear message if a required field, such as a slug, is missing.

## Front matter drives the metadata

Every article declares its title, description, date and categories in front matter. The layout turns those values into the page title, meta description, canonical URL and structured data, so nothing is written twice:

```yaml
---
layout: post
title: "Example article"
description: "One or two sentences that describe the article."
date: 2026-01-15
categories:
  - Web Development
tags:
  - Jekyll
---
```

## Checks run before anything is published

The build is validated twice. Jekyll itself fails on missing required front matter. A separate script then inspects the generated HTML for duplicate titles, missing canonical links, broken internal links and invalid JSON-LD. Catching these problems in the build is cheaper than finding them after a deployment.

## Hosting

Cloudflare Pages builds the site from the GitHub repository on every push to `main`, and builds a preview for each pull request. Response headers such as caching rules and the content security policy are set in a `_headers` file that ships with the site.

## What I would change next

The next improvements are on the content side: more articles, more detail on each project, and real screenshots for each product. The architecture already makes those cheap to add.
