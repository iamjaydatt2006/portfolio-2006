---
title: Skills
seo_title: Technical Skills | Jaydatt Khodave
description: Technical skills of Jaydatt Khodave across frontend, backend, programming languages, databases, APIs, cloud infrastructure, and development tools.
permalink: /skills/
lead: Technologies and tools I use to design, build, and ship web products&mdash;grouped by area.
---
<div class="container">
  {%- for group in site.data.skills %}
  {%- assign slug = group.category | slugify %}
  <section class="section{% if forloop.first %} section--first{% endif %} section__grid" aria-labelledby="{{ slug }}-title">
    <div>
      <h2 class="section__title" id="{{ slug }}-title"><span class="section__icon" aria-hidden="true"><i class="fa-solid {{ group.icon }}"></i></span>{{ group.category }}</h2>
      {%- if group.description %}
      <p class="section__note">{{ group.description }}</p>
      {%- endif %}
    </div>
    <div class="section__body">
      <ul class="skill-list">
        {%- for item in group.items %}
        <li>{{ item }}</li>
        {%- endfor %}
      </ul>
    </div>
  </section>
  {%- endfor %}
  <p class="skills-note muted">Listed technologies reflect tools I use across my projects and ongoing learning. I focus on building real things with them rather than assigning arbitrary proficiency scores.</p>
</div>
