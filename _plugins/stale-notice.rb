# 오래된 글 고지 훅 — 문구·판정(게시 연·월 절대 날짜)은 _includes/stale-notice.html 한 곳에 있다.
#
# series.rb 와 같은 3단계다(같은 이유):
# 1) posts pre_render: 본문 앞에 include 를 마커로 감싸 붙인다(Liquid 로 렌더되게).
# 2) posts post_convert: 렌더된 블록을 본문에서 떼어 data 에 보관한다 — post.content 는 검색 색인·RSS·
#    읽는 시간 계산이 쓰므로 고지 문구가 섞이면 안 된다.
# 3) posts post_render: 최종 HTML 의 본문 영역(<div class="content">) 맨 앞에 끼운다.
#    priority :low = series.rb(기본 우선순위)가 연재 안내를 끼운 뒤에 돈다 → 고지가 연재 안내보다 위에 온다.
# render_with_liquid: false 인 글은 include 가 안 돌아 건너뛴다. 끼울 자리를 못 찾으면 경고만 남긴다.

module StaleNotice
  OPEN = '<!-- stale-notice -->'.freeze
  CLOSE = '<!-- /stale-notice -->'.freeze
  RE = /#{Regexp.escape(OPEN)}.*?#{Regexp.escape(CLOSE)}/m

  module_function

  def enabled?(post)
    post.data['render_with_liquid'] != false
  end
end

Jekyll::Hooks.register :posts, :pre_render do |post|
  next unless StaleNotice.enabled?(post)

  post.content = "#{StaleNotice::OPEN}\n{% include stale-notice.html %}\n#{StaleNotice::CLOSE}\n\n" + post.content
end

Jekyll::Hooks.register :posts, :post_convert do |post|
  next unless StaleNotice.enabled?(post)

  block = post.content[StaleNotice::RE].to_s
  post.content = post.content.sub(StaleNotice::RE, '')
  # 마커 사이가 비었으면(180일 전) 아무것도 끼우지 않는다.
  inner = block.sub(StaleNotice::OPEN, '').sub(StaleNotice::CLOSE, '').strip
  post.data['stale_notice_html'] = inner.empty? ? nil : block
end

Jekyll::Hooks.register :posts, :post_render, priority: :low do |post|
  html = post.data['stale_notice_html']
  next if html.nil?

  start_re = /<div class="content">/
  if post.output =~ start_re
    post.output = post.output.sub(start_re) { "#{Regexp.last_match(0)}#{html}" }
  else
    Jekyll.logger.warn 'stale-notice:', "#{post.relative_path} — 글 레이아웃에서 본문 영역을 못 찾아 오래된 글 고지를 못 붙였다"
  end
end
