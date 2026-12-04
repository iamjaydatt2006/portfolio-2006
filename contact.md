---
title: Contact
seo_title: Contact Jaydatt Khodave
description: Get in touch with Jaydatt Khodave about projects, collaboration, or software and web development opportunities.
permalink: /contact/
lead: Interested in a project, collaboration, or just want to talk about technology? I'd be glad to hear from you.
hide_cta: true
---
<section class="section section--first" aria-labelledby="reach-title">
  <div class="container section__grid">
    <h2 class="section__title" id="reach-title">Get in touch</h2>
    <div class="section__body">
      <p class="contact-email">
        <a href="mailto:{{ site.author.email }}" id="contact-email">{{ site.author.email }}</a>
      </p>
      <p class="muted contact-note">Email is the best way to reach me. I read every message.</p>
      <div class="actions">
        <a class="button button--primary" href="mailto:{{ site.author.email }}"><i class="fa-solid fa-envelope" aria-hidden="true"></i> Send an email</a>
        <button class="button" type="button" data-copy="{{ site.author.email }}" hidden><i class="fa-regular fa-copy" aria-hidden="true"></i> Copy email address</button>
      </div>
      <p class="sr-only" role="status" aria-live="polite" data-copy-status></p>
      <p class="copy-feedback" aria-hidden="true" data-copy-visible></p>

      <dl class="contact__list">
        <div><dt>Name</dt><dd>{{ site.author.name }}</dd></div>
        <div><dt>Location</dt><dd>{{ site.author.location }}</dd></div>
        <div><dt>Email</dt><dd><a href="mailto:{{ site.author.email }}">{{ site.author.email }}</a></dd></div>
        <div><dt>GitHub</dt><dd><a href="{{ site.social.github }}" rel="me noopener noreferrer" target="_blank"><i class="fa-brands fa-github" aria-hidden="true"></i> {{ site.social.github | remove: 'https://' }}<span class="sr-only"> (opens in new tab)</span></a></dd></div>
        <div><dt>LinkedIn</dt><dd><a href="{{ site.social.linkedin }}" rel="me noopener noreferrer" target="_blank"><i class="fa-brands fa-linkedin" aria-hidden="true"></i> {{ site.social.linkedin | remove: 'https://www.' | remove: 'https://' | split: '/' | join: '/' }}<span class="sr-only"> (opens in new tab)</span></a></dd></div>
      </dl>
    </div>
  </div>
</section>
