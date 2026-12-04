---
title: About
seo_title: About Jaydatt Khodave | Software & Full-Stack Web Developer
description: About Jaydatt Khodave, a B.Tech CSE student at MGM University and founder of It Is Unique Official, focused on software engineering and full-stack web development.
permalink: /about/
schema_type: AboutPage
lead: A B.Tech CSE student and software developer from Maharashtra, India, building practical digital products for the web.
---
<div class="container">
  <section class="section section--first section__grid" aria-labelledby="background-title">
    <h2 class="section__title" id="background-title">Background</h2>
    <div class="section__body prose">
      <p>I'm {{ site.author.name }}, a software and full-stack web developer based in {{ site.author.location }}. I'm currently pursuing a {{ site.author.education }} at {{ site.author.university }} (2025&ndash;{{ site.author.graduation_year }}), where I'm building a solid foundation in computer science while applying it through real projects.</p>
      <p>Most of my work sits at the intersection of clean interfaces and dependable backend logic. I enjoy building products end to end&mdash;from the structure of a page to the APIs and data that power it.</p>
    </div>
  </section>

  <section class="section section__grid" aria-labelledby="focus-title">
    <h2 class="section__title" id="focus-title">What I focus on</h2>
    <div class="section__body prose">
      <p>My primary interests are software engineering and full-stack web development. I work across frontend and backend development, REST APIs, databases, and web infrastructure, and I'm particularly interested in modern web technologies and platforms like Cloudflare that make reliable deployment accessible.</p>
      <p>I like projects that have a clear purpose: a tool that solves a problem, a website that communicates well, or a system that makes a process simpler. You can see the technologies I use on the <a href="{{ '/skills/' | relative_url }}">skills page</a> and the things I've built on the <a href="{{ '/projects/' | relative_url }}">projects page</a>.</p>
    </div>
  </section>

  <section class="section section__grid" aria-labelledby="approach-title">
    <h2 class="section__title" id="approach-title">How I work</h2>
    <div class="section__body prose">
      <p>I value clarity, performance, and usability. I prefer straightforward solutions that are easy to understand and maintain, and I care about the details that make software dependable&mdash;responsive layouts, accessible markup, and predictable behavior across devices.</p>
      <p>As a student and builder, I'm deliberate about learning: I treat every project as a chance to deepen my engineering judgment, not just to ship a feature.</p>
    </div>
  </section>

  <section class="section section__grid" aria-labelledby="org-title">
    <h2 class="section__title" id="org-title">Organization</h2>
    <div class="section__body prose">
      <p>In 2023 I founded <a href="{{ site.organization.url }}" target="_blank" rel="noopener noreferrer">{{ site.organization.name }}<span class="sr-only"> (opens in new tab)</span></a>, an independent venture focused on open-source software and developer tools. It's where I build and publish websites and digital products under my own direction.</p>
      <p>More context is on the <a href="{{ '/experience/' | relative_url }}">experience</a> and <a href="{{ '/education/' | relative_url }}">education</a> pages.</p>
    </div>
  </section>

  <section class="section section__grid" aria-labelledby="links-title">
    <h2 class="section__title" id="links-title">Elsewhere</h2>
    <div class="section__body">
      <ul class="list-rules">
        <li><a href="{{ site.social.github }}" rel="me noopener noreferrer" target="_blank"><i class="fa-brands fa-github" aria-hidden="true"></i> GitHub<span class="sr-only"> (opens in new tab)</span></a> <span class="muted"> &mdash; projects and source code</span></li>
        <li><a href="{{ site.social.linkedin }}" rel="me noopener noreferrer" target="_blank"><i class="fa-brands fa-linkedin" aria-hidden="true"></i> LinkedIn<span class="sr-only"> (opens in new tab)</span></a> <span class="muted"> &mdash; professional profile</span></li>
        <li><a href="mailto:{{ site.author.email }}"><i class="fa-solid fa-envelope" aria-hidden="true"></i> {{ site.author.email }}</a></li>
      </ul>
    </div>
  </section>
</div>
