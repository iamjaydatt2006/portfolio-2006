---
title: Education
seo_title: Education | Jaydatt Khodave
description: Education of Jaydatt Khodave, pursuing a B.Tech in Computer Science & Engineering at MGM University (2025–2029).
permalink: /education/
lead: Academic foundation in computer science and engineering.
---
<section class="section section--first" aria-labelledby="academic-title">
  <div class="container">
    <div class="section-head">
      <h2 class="section-head__title" id="academic-title">Academic timeline</h2>
    </div>
    <ol class="timeline">
      {%- for entry in site.data.education %}
      {% include timeline-entry.html period=entry.period tag=entry.status title=entry.title subtitle=entry.institution text=entry.summary meta=entry.location %}
      {%- endfor %}
    </ol>
  </div>
</section>

<section class="section" aria-labelledby="focus-title">
  <div class="container section__grid">
    <h2 class="section__title" id="focus-title">Focus areas</h2>
    <div class="section__body prose">
      <p>Alongside my coursework, I focus on software engineering fundamentals, full-stack web development, and modern web technologies&mdash;applying what I learn through hands-on <a href="{{ '/projects/' | relative_url }}">projects</a>.</p>
    </div>
  </div>
</section>
