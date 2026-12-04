---
title: Experience
seo_title: Experience | Jaydatt Khodave
description: Experience of Jaydatt Khodave as founder of It Is Unique Official, building websites, web applications, and developer tools since 2023.
permalink: /experience/
lead: Independent work and project experience, presented separately from formal employment.
---
<section class="section section--first" aria-labelledby="entrepreneurship-title">
  <div class="container">
    <div class="section-head">
      <h2 class="section-head__title" id="entrepreneurship-title">Independent work</h2>
    </div>
    <ol class="timeline">
      {%- for entry in site.data.experience %}
      {% include timeline-entry.html period=entry.period tag=entry.type title=entry.title subtitle=entry.organization subtitle_url=entry.url text=entry.summary items=entry.responsibilities %}
      {%- endfor %}
    </ol>
  </div>
</section>

<section class="section" aria-labelledby="projects-title">
  <div class="container section__grid">
    <h2 class="section__title" id="projects-title">Project work</h2>
    <div class="section__body prose">
      <p>Beyond the role above, I build personal and open-source projects to apply what I learn&mdash;from web applications to management systems. Each project has its own page with context, features, and links.</p>
      <p><a class="link-more" href="{{ '/projects/' | relative_url }}">Browse projects</a></p>
    </div>
  </div>
</section>

<section class="section" aria-labelledby="education-link-title">
  <div class="container section__grid">
    <h2 class="section__title" id="education-link-title">Education</h2>
    <div class="section__body prose">
      <p>I'm pursuing a {{ site.author.education }} at {{ site.author.university }} (expected {{ site.author.graduation_year }}).</p>
      <p><a class="link-more" href="{{ '/education/' | relative_url }}">View education</a></p>
    </div>
  </div>
</section>
