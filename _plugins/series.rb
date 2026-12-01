# 연재(시리즈) 훅
#
# 1) site post_read
#    - 연재 글에 image: 가 없고 그 연재에 cover 가 있으면 cover 를 기본 이미지로 둔다(og:image·글 상단).
#      ⚠️ posts :post_init 에선 front matter 를 아직 안 읽어 series 가 비어 있다 — 그래서 여기서 한다.
#    - series_order 가 1 이상 정수가 아니면 경고하고 그 글은 연재 표시에서 뺀다(번호 빈 문구가 공개되지 않게).
#    - 연재 탭 제목: Chirpy head.html 은 탭 <title> 을 로케일 tabs[제목] 에서만 찾고 기본값이 없다 →
#      로케일 파일을 덮지 않고 메모리에서 키를 채운다(사이드바는 tabs[파일명] 을 본다).
# 2) posts pre_render: 본문 앞뒤에 연재 안내 include 를 마커로 감싸 붙인다(Liquid 로 렌더되게).
# 3) posts post_convert: 렌더된 두 블록을 본문에서 떼어 data 에 보관한다 — post.content 는 검색 색인
#    (search.json)·RSS·읽는 시간 계산이 쓰므로 깨끗해야 한다. kramdown 각주와의 순서 문제도 여기서 사라진다.
# 4) posts post_render: 최종 HTML 의 본문 영역(<div class="content">) 맨 앞·맨 끝에 끼운다.
# 5) pages post_render: 홈(목록) 카드에 "연재 short N화" 꼬리표. 홈 레이아웃(_layouts/home.html) 사본을
#    고치지 않고 렌더 결과에 끼운다 — 그 사본은 테마 업그레이드 때 통째로 다시 복사되는 파일이라서다.
# 끼울 자리를 못 찾으면 빌드는 멈추지 않고 경고를 남긴다.

require 'cgi'

module SeriesHook
  MARK = {
    'top' => ['<!-- series-top -->', '<!-- /series-top -->'],
    'bottom' => ['<!-- series-bottom -->', '<!-- /series-bottom -->']
  }.freeze

  module_function

  def series_for(site, id)
    (site.data['series'] || []).find { |s| s['id'] == id }
  end

  def active?(post)
    post.data['series_active'] == true
  end

  def block_re(pos)
    open, close = MARK[pos]
    /#{Regexp.escape(open)}.*?#{Regexp.escape(close)}/m
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  lang = site.config['lang'].to_s
  tabs = site.data.dig('locales', lang, 'tabs')
  if tabs.is_a?(Hash)
    tabs['series'] ||= '연재'
    tabs['연재'] ||= '연재'
  end

  site.posts.docs.select { |p| p.data['series'] }.group_by { |p| p.data['series'] }.each do |id, eps|
    s = SeriesHook.series_for(site, id)
    if s.nil?
      Jekyll.logger.warn 'series:', "미등록 연재 id '#{id}' (_data/series.yml) — #{eps.map(&:relative_path).join(', ')}"
      next
    end
    eps.each do |p|
      order = p.data['series_order']
      unless order.is_a?(Integer) && order >= 1
        Jekyll.logger.warn 'series:', "#{p.relative_path} — series_order 가 1 이상 정수가 아니다(연재 표시에서 뺀다)"
        next
      end
      if p.data['render_with_liquid'] == false
        Jekyll.logger.warn 'series:', "#{p.relative_path} — render_with_liquid: false 라 연재 안내를 붙이지 않는다"
      else
        p.data['series_active'] = true
      end
      unless p.data['description']
        Jekyll.logger.warn 'series:', "#{p.relative_path} — 연재 글에 description 이 없다(홈 카드 요약이 본문 첫머리가 된다)"
      end
      if s['cover'] && !p.data.key?('image')
        p.data['image'] = { 'path' => s['cover'], 'alt' => s['cover_alt'] || s['title'] }
      end
    end
    eps.group_by { |p| p.data['series_order'] }.each do |order, same|
      next if same.size < 2
      Jekyll.logger.warn 'series:', "연재 '#{id}' #{order}화 중복 — #{same.map(&:relative_path).join(', ')}"
    end
  end
end

Jekyll::Hooks.register :posts, :pre_render do |post|
  next unless SeriesHook.active?(post)

  top_o, top_c = SeriesHook::MARK['top']
  bot_o, bot_c = SeriesHook::MARK['bottom']
  post.content = "#{top_o}\n{% include series-nav.html position='top' %}\n#{top_c}\n\n" + post.content +
                 "\n\n#{bot_o}\n{% include series-nav.html position='bottom' %}\n#{bot_c}\n"
end

Jekyll::Hooks.register :posts, :post_convert do |post|
  next unless SeriesHook.active?(post)

  %w[top bottom].each do |pos|
    re = SeriesHook.block_re(pos)
    post.data["series_#{pos}_html"] = post.content[re]
    post.content = post.content.sub(re, '')
  end
end

Jekyll::Hooks.register :posts, :post_render do |post|
  next unless SeriesHook.active?(post)

  top = post.data['series_top_html'].to_s
  bottom = post.data['series_bottom_html'].to_s
  out = post.output
  start_re = /<div class="content">/
  end_re = %r{</div>(\s*<div class="post-tail-wrapper)}
  if out =~ start_re && out =~ end_re
    out = out.sub(start_re) { "#{Regexp.last_match(0)}#{top}" }
    out = out.sub(end_re) { "#{bottom}</div>#{Regexp.last_match(1)}" }
    post.output = out
  else
    Jekyll.logger.warn 'series:', "#{post.relative_path} — 글 레이아웃에서 본문 영역을 못 찾아 연재 안내를 못 붙였다"
  end
end

Jekyll::Hooks.register :pages, :post_render do |page|
  next unless page.data['layout'] == 'home'
  next unless page.output&.include?('post-preview')

  site = page.site
  base = site.config['baseurl'].to_s
  site.posts.docs.each do |post|
    next unless SeriesHook.active?(post)

    href = "#{base}#{post.url}"
    next unless page.output.include?(%(href="#{href}" class="post-preview))  # 이 쪽에 그 글 카드가 있을 때만

    s = SeriesHook.series_for(site, post.data['series'])
    label = CGI.escapeHTML("연재 #{s['short'] || s['title']} #{post.data['series_order']}화")
    badge = %(<p class="series-badge small text-muted mb-1"><i class="fas fa-book-open fa-fw me-1"></i>#{label}</p>)
    # 같은 카드(</article> 이전) 안의 card-body 첫머리에만 끼운다 — 다음 카드로 넘어가 매치하지 않게.
    re = %r{(<a href="#{Regexp.escape(href)}" class="post-preview[^"]*">(?:(?!</article>).)*?<div class="card-body d-flex flex-column">)}m
    if page.output =~ re
      page.output = page.output.sub(re) { "#{Regexp.last_match(1)}#{badge}" }
    else
      Jekyll.logger.warn 'series:', "#{page.url} — #{post.relative_path} 카드 마크업을 못 찾아 연재 꼬리표를 못 붙였다"
    end
  end
end
