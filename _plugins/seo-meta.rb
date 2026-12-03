# 검색 메타 보정 훅 — 테마(head.html)·jekyll-seo-tag 사본을 두지 않고 렌더 결과·page data 에서 고친다.
# (사본은 테마 업그레이드 때 통째로 다시 복사돼야 하는 파일이라 덮어쓰지 않는다 — series.rb 와 같은 방식)
#
# 1) pages pre_render: 홈 목록 2쪽 이후에 쪽마다 다른 description 을 준다(쪽 번호 + 그 쪽 첫 글 제목 + 편수).
#    jekyll-seo-tag 는 page.description 을 읽으므로 description·og·twitter·JSON-LD 가 함께 바뀐다.
# 2) pages post_render: 홈 목록의 <title>·og:title·twitter:title 을 "사이트명 — tagline"(2쪽부터 " · N쪽")으로.
#    Chirpy head.html 은 홈에서 site.title 만 쓴다.
# 3) posts post_render: 글 JSON-LD(BlogPosting)에 image·publisher 를 채운다. og:image 는 테마가 넣지만
#    JSON-LD 엔 page.image 가 있을 때만 들어간다 — 없으면 og:image 와 같은 대표 이미지(social_preview_image).
# 끼울 자리를 못 찾으면 빌드는 멈추지 않고 경고만 남긴다.

require 'cgi'
require 'json'

module SeoMeta
  LD_RE = %r{(<script type="application/ld\+json">)(.*?)(</script>)}m

  module_function

  def home_title(site, page_no)
    base = [site.config['title'], site.config['tagline']].compact.map(&:to_s).reject(&:empty?).join(' — ')
    page_no && page_no > 1 ? "#{base} · #{page_no}쪽" : base
  end

  def absolute(site, path)
    return path if path.to_s.include?('://')
    site.config['url'].to_s.chomp('/') + site.config['baseurl'].to_s + path.to_s
  end

  # <script> 안에 그대로 들어가므로 "</" 를 "<\/" 로 — 값에 </script> 가 섞여도 스크립트가 일찍 닫히지 않게(JSON 으로는 같은 값).
  def ld_json(obj)
    JSON.generate(obj).gsub('</', '<\\/')
  end

  def replace_meta(html, attr, name, value)
    esc = CGI.escapeHTML(value)
    html.sub(/(<meta #{attr}="#{Regexp.escape(name)}" content=")[^"]*(")/) { "#{$1}#{esc}#{$2}" }
  end
end

Jekyll::Hooks.register :pages, :pre_render do |page, payload|
  next unless page.data['layout'] == 'home' && page.pager
  pager = page.pager
  next unless pager.page > 1

  posts = pager.posts || []
  first = posts.first&.data&.fetch('title', nil)
  desc = "#{page.site.config['tagline']} — 글 목록 #{pager.page}쪽(전체 #{pager.total_pages}쪽)."
  desc += " 「#{first}」 외 #{posts.size - 1}편." if first && posts.size > 1
  desc += " 「#{first}」." if first && posts.size == 1
  page.data['description'] = desc
  # Page#to_liquid 는 data 의 사본이라 이미 만들어진 payload['page'] 에도 넣어야 템플릿이 본다.
  payload['page']['description'] = desc if payload['page'].respond_to?(:[]=)
end

Jekyll::Hooks.register :pages, :post_render do |page|
  next unless page.data['layout'] == 'home' && page.output
  page_no = page.pager ? page.pager.page : 1
  title = SeoMeta.home_title(page.site, page_no)
  html = page.output
  unless html.sub!(%r{<title>[^<]*</title>}) { "<title>#{CGI.escapeHTML(title)}</title>" }
    Jekyll.logger.warn('seo-meta:', "홈 <title> 자리를 못 찾음 — #{page.url}")
    next
  end
  html = SeoMeta.replace_meta(html, 'property', 'og:title', title)
  html = SeoMeta.replace_meta(html, 'name', 'twitter:title', title)
  page.output = html
end

Jekyll::Hooks.register :posts, :post_render do |post|
  next unless post.output
  site = post.site
  image = site.config['social_preview_image']
  m = SeoMeta::LD_RE.match(post.output)
  unless m
    Jekyll.logger.warn('seo-meta:', "JSON-LD 자리를 못 찾음 — #{post.url}")
    next
  end
  begin
    ld = JSON.parse(m[2])
  rescue JSON::ParserError
    Jekyll.logger.warn('seo-meta:', "JSON-LD 파싱 실패 — #{post.url}")
    next
  end
  ld['image'] ||= SeoMeta.absolute(site, image) if image
  ld['publisher'] ||= {
    '@type' => 'Person',
    'name' => site.config.dig('social', 'name') || site.config['title'],
    'url' => SeoMeta.absolute(site, '/')
  }
  post.output = post.output.sub(SeoMeta::LD_RE) { "#{$1} #{SeoMeta.ld_json(ld)}#{$3}" }
end

# 4) documents(tabs) post_render: 탭(About·태그·카테고리·아카이브·연재)의 og:title·twitter:title·JSON-LD headline 을
#    <title> 과 같은 로케일 탭 이름으로. jekyll-seo-tag 는 front matter title(영어 About·Tags…)을 쓰는데
#    Chirpy <title> 은 로케일 tabs[키] 를 쓴다.
# 탭은 Page 가 아니라 tabs 컬렉션 Document 라 :documents 에 건다.
Jekyll::Hooks.register :documents, :post_render do |page|
  next unless page.collection&.label == 'tabs' && page.output
  m = %r{<title>([^<]*)</title>}.match(page.output)
  next unless m
  sep = " | #{page.site.config['title']}"
  name = CGI.unescapeHTML(m[1]).delete_suffix(sep).strip
  next if name.empty?
  html = SeoMeta.replace_meta(page.output, 'property', 'og:title', name)
  html = SeoMeta.replace_meta(html, 'name', 'twitter:title', name)
  if (ld_m = SeoMeta::LD_RE.match(html))
    begin
      ld = JSON.parse(ld_m[2])
      ld['headline'] = name if ld.key?('headline')
      html = html.sub(SeoMeta::LD_RE) { "#{$1} #{SeoMeta.ld_json(ld)}#{$3}" }
    rescue JSON::ParserError
      Jekyll.logger.warn('seo-meta:', "JSON-LD 파싱 실패 — #{page.url}")
    end
  end
  page.output = html
end
