# frozen_string_literal: true

# 접근성 보정 훅(BW-44) — 테마 사본(head.html·refactor-content.html)을 두지 않고 렌더 결과에서 고친다(seo-meta.rb 와 같은 방식).
#
# 1) 화면 확대 허용: 테마 head.html 의 viewport 메타에 든 `user-scalable=no` 를 뺀다(저시력 독자가 핀치 확대를 못 한다).
# 2) 글 제목 옆 '#' 앵커(refactor-content.html 이 만든다)는 아이콘뿐이라 접근 가능한 이름이 없다.
#    마우스용 보조 링크이므로 보조기기·탭 순서에서 뺀다(aria-hidden + tabindex=-1). 제목 자체와 목차 링크는 그대로다.
# 두 치환 모두 다시 돌려도 결과가 같다. 치환이 빗나가면(테마 마크업이 바뀐 것) 빌드 로그에 `a11y-render:` 경고를 남긴다 —
# viewport 는 production 빌드에서만 본다(개발 빌드는 compress 를 건너뛰어 메타가 여러 줄이라 패턴이 못 문다).
module A11yRender
  # 가운데(뒤 구분자째 뺀다) · 맨 끝(앞 쉼표째 뺀다) 두 위치 모두 쉼표가 하나만 남게
  VIEWPORT_RE = /(<meta name="viewport" content="[^"]*?)(?:user-scalable=no(?:\s*,\s*|\s+)|,?\s*user-scalable=no(?="))/
  ANCHOR_MARK = 'class="anchor text-muted">'
  ANCHOR_RE = /<a href="#([^"]*)" class="anchor text-muted">/

  @counts = Hash.new(0)

  class << self
    attr_reader :counts

    def patch(html)
      html = html.sub(VIEWPORT_RE) do
        @counts[:viewport] += 1
        Regexp.last_match(1)
      end
      return html unless html.include?(ANCHOR_MARK)

      html.gsub(ANCHOR_RE) do
        @counts[:anchor] += 1
        %(<a href="##{Regexp.last_match(1)}" class="anchor text-muted" aria-hidden="true" tabindex="-1">)
      end
    end
  end
end

Jekyll::Hooks.register :site, :pre_render do
  A11yRender.counts.clear
end

Jekyll::Hooks.register [:documents, :pages], :post_render do |doc|
  next unless doc.output&.include?('user-scalable=no') || doc.output&.include?(A11yRender::ANCHOR_MARK)

  doc.output = A11yRender.patch(doc.output)
  A11yRender.counts[:viewport_left] += 1 if doc.output.include?('user-scalable=no')
end

Jekyll::Hooks.register :site, :post_render do |site|
  if Jekyll.env == 'production' && A11yRender.counts[:viewport_left].positive?
    Jekyll.logger.warn('a11y-render:', "user-scalable=no 가 남은 페이지 #{A11yRender.counts[:viewport_left]}개 — 테마 head.html viewport 문구가 바뀌었는지 확인")
  end
  if site.posts.docs.any? && A11yRender.counts[:anchor].zero?
    Jekyll.logger.warn('a11y-render:', '제목 앵커(class="anchor text-muted")를 한 곳도 못 찾음 — 테마 refactor-content.html 이 바뀌었는지 확인')
  end
end
