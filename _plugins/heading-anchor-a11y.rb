# frozen_string_literal: true

# 글 제목 옆 '#' 앵커(테마 refactor-content.html 이 만든다)는 아이콘뿐이라 접근 가능한 이름이 없다.
# 마우스용 보조 링크이므로 보조기기·탭 순서에서 뺀다(aria-hidden + tabindex=-1). 제목 자체와 목차 링크는 그대로다.
# 테마를 올릴 때 앵커 마크업(class="anchor text-muted")이 바뀌었는지 확인한다 — 바뀌면 이 치환은 조용히 0건이 된다.
module HeadingAnchorA11y
  def self.patch(html)
    html.gsub(/<a href="#([^"]*)" class="anchor text-muted">/) do
      %(<a href="##{Regexp.last_match(1)}" class="anchor text-muted" aria-hidden="true" tabindex="-1">)
    end
  end
end

Jekyll::Hooks.register [:documents, :pages], :post_render do |doc|
  next unless doc.output&.include?('class="anchor text-muted"')

  doc.output = HeadingAnchorA11y.patch(doc.output)
end
