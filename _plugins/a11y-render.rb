# frozen_string_literal: true

# 접근성 보정 훅(BW-44) — 테마 사본(head.html·refactor-content.html)을 두지 않고 렌더 결과에서 고친다(seo-meta.rb 와 같은 방식).
#
# 1) 화면 확대 허용: 테마 head.html 의 viewport 메타에 든 `user-scalable=no` 를 뺀다(저시력 독자가 핀치 확대를 못 한다).
# 2) 글 제목 옆 '#' 앵커(refactor-content.html 이 만든다)는 아이콘뿐이라 접근 가능한 이름이 없다.
#    마우스용 보조 링크이므로 보조기기·탭 순서에서 뺀다(aria-hidden + tabindex=-1). 제목 자체와 목차 링크는 그대로다.
# 테마를 올릴 때 두 마크업(viewport 문구·class="anchor text-muted")이 바뀌었는지 확인한다 — 바뀌면 치환이 조용히 0건이 된다
# (docs/theme-overrides.md 점검 명령 참고). 두 치환 모두 다시 돌려도 결과가 같다.
module A11yRender
  VIEWPORT_RE = /(<meta name="viewport" content="[^"]*?)user-scalable=no,?\s*/
  ANCHOR_RE = /<a href="#([^"]*)" class="anchor text-muted">/

  module_function

  def patch(html)
    html = html.sub(VIEWPORT_RE) { Regexp.last_match(1) }
    return html unless html.include?('class="anchor text-muted">')

    html.gsub(ANCHOR_RE) { %(<a href="##{Regexp.last_match(1)}" class="anchor text-muted" aria-hidden="true" tabindex="-1">) }
  end
end

Jekyll::Hooks.register [:documents, :pages], :post_render do |doc|
  next unless doc.output&.include?('user-scalable=no') || doc.output&.include?('class="anchor text-muted">')

  doc.output = A11yRender.patch(doc.output)
end
