---
seo:
  type: CollectionPage
# 연재 탭 — 연재 정의는 _data/series.yml, 글은 front matter series·series_order
title: 연재
icon: fas fa-book-open
order: 0
---

여러 편에 걸쳐 이어지는 글을 연재로 묶었습니다. 1화부터 순서대로 읽으면 됩니다.

{% for s in site.data.series %}
{%- assign eps = site.posts | where: 'series', s.id | where: 'series_active', true | where_exp: 'p', 'p.hidden != true' | sort: 'series_order' -%}
{%- comment -%} 공개된 화가 0편인 연재는 그리지 않는다 — 표지·소개만 있는 빈 책이 '이미 연재 중'처럼 보이지 않게 {%- endcomment -%}
{%- if eps.size == 0 -%}{%- continue -%}{%- endif -%}
<section id="{{ s.id }}" class="card mb-4">
  {%- if s.cover %}
  <a href="{{ eps.first.url | relative_url }}"><img src="{{ s.cover | relative_url }}" alt="{{ s.cover_alt | default: s.title }}" class="card-img-top" width="1200" height="630" loading="lazy"></a>
  {%- endif %}
  <div class="card-body">
    <h2 class="h4 card-title mt-0" data-toc-skip>{{ s.title | escape }}</h2>
    <p class="card-text text-muted">{{ s.description | escape }}</p>
    <p class="small text-muted mb-2">전체 {{ eps | size }}화</p>
    <ol class="mb-0 ps-4">
      {%- for ep in eps %}
      <li><a href="{{ ep.url | relative_url }}">{{ ep.title }}</a> <span class="small text-muted">· {{ ep.date | date: '%Y.%m.%d' }}</span></li>
      {%- endfor %}
    </ol>
  </div>
</section>
{% endfor %}
