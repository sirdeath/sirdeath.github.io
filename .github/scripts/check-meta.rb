# frozen_string_literal: true

# 글 front matter 메타 점검 (site-checks 워크플로의 meta 잡).
# 읽기 전용이다 — 파일을 고치지 않고, 결과를 표준출력과 GITHUB_STEP_SUMMARY 에 쓴다.
# 기본은 알림만(exit 0). 빌드를 깨뜨리는 문제(YAML 파싱 실패·숫자 태그)만 --strict 에서 exit 1.
#
# 사용: ruby .github/scripts/check-meta.rb [--strict] [posts_dir]

require "yaml"
require "date"

strict = ARGV.delete("--strict")
posts_dir = ARGV[0] || "_posts"
TAG_LIMIT = 8 # 글당 태그가 이보다 많으면 표기(정비안 4단계: 태그 121 → 30 안팎)

FRONT_MATTER = /\A---\s*\n(.*?)\n---\s*(\n|\z)/m
DATE_FORMAT = /\A\d{4}-\d{2}-\d{2} \d{2}:\d{2}(:\d{2})? [+-]\d{4}\z/

posts = []
broken = []

Dir.glob(File.join(posts_dir, "*.md")).sort.each do |path|
  text = File.read(path, encoding: "UTF-8")
  m = text.match(FRONT_MATTER)
  unless m
    broken << [path, "front matter 없음"]
    next
  end
  begin
    # date 형식은 원문 줄(raw_date)로 따로 본다 — 여기선 Time 해석을 허용만 한다.
    fm = YAML.safe_load(m[1], permitted_classes: [Date, Time], aliases: false) || {}
  rescue Psych::Exception => e
    broken << [path, "YAML 파싱 실패: #{e.message.lines.first.strip}"]
    next
  end
  raw_date = m[1][/^date:\s*(.+)$/, 1]&.strip&.delete('"\'')
  posts << { path: path, fm: fm, raw_date: raw_date }
end

def list(v)
  case v
  when nil then []
  when Array then v
  else [v]
  end
end

published = posts.reject { |p| p[:fm]["published"] == false }

no_desc   = published.select { |p| p[:fm]["description"].to_s.strip.empty? }
no_image  = published.select { |p| p[:fm]["image"].nil? || p[:fm]["image"].to_s.strip.empty? }
many_tags = published.select { |p| list(p[:fm]["tags"]).size > TAG_LIMIT }
num_tags  = posts.select { |p| list(p[:fm]["tags"]).any? { |t| t.is_a?(Numeric) } }
bad_date  = posts.reject { |p| p[:raw_date].to_s.match?(DATE_FORMAT) }

tag_count = Hash.new(0)
published.each { |p| list(p[:fm]["tags"]).map(&:to_s).uniq.each { |t| tag_count[t] += 1 } }
single_tags = tag_count.select { |_, n| n == 1 }.keys.sort

cat_count = Hash.new(0)
published.each { |p| cat_count[list(p[:fm]["categories"]).map(&:to_s).join(" / ")] += 1 }
orphan_cats = cat_count.select { |_, n| n == 1 }.keys.sort

def names(ps)
  ps.map { |p| "`#{File.basename(p[:path])}`" }.join(", ")
end

out = []
out << "## 메타 점검"
out << ""
out << "| 항목 | 값 |"
out << "|---|---|"
out << "| 글(공개) | #{published.size} / 전체 #{posts.size} |"
out << "| `description` 없음 | #{no_desc.size} |"
out << "| `image`(OG) 없음 | #{no_image.size} |"
out << "| 태그 종류 | #{tag_count.size} (한 글에만 쓰인 태그 #{single_tags.size}) |"
out << "| 태그 #{TAG_LIMIT}개 초과 글 | #{many_tags.size} |"
out << "| 카테고리 조합 | #{cat_count.size} (글 1편뿐인 조합 #{orphan_cats.size}) |"
out << "| ⛔ 숫자 태그(따옴표 없음 → 빌드 에러) | #{num_tags.size} |"
out << "| `date` 형식 불일치(`YYYY-MM-DD HH:MM:SS +0900`) | #{bad_date.size} |"
out << "| ⛔ front matter 파싱 실패 | #{broken.size} |"
out << ""
out << "- `description` 없음: #{names(no_desc)}" unless no_desc.empty?
out << "- 태그 #{TAG_LIMIT}개 초과: #{names(many_tags)}" unless many_tags.empty?
out << "- 글 1편뿐인 카테고리 조합: #{orphan_cats.map { |c| "`#{c}`" }.join(", ")}" unless orphan_cats.empty?
out << "- ⛔ 숫자 태그: #{names(num_tags)}" unless num_tags.empty?
out << "- `date` 형식 불일치: #{names(bad_date)}" unless bad_date.empty?
broken.each { |path, why| out << "- ⛔ `#{File.basename(path)}`: #{why}" }
out << ""
out << "_`image` 없음은 정비안 3단계(OG 이미지) 전까지 전 글이 해당한다 — 알림이지 실패가 아니다._"

report = out.join("\n") + "\n"
puts report
if (summary = ENV["GITHUB_STEP_SUMMARY"]) && !summary.empty?
  File.open(summary, "a") { |f| f.write(report) }
end

exit((strict && (num_tags.any? || broken.any?)) ? 1 : 0)
