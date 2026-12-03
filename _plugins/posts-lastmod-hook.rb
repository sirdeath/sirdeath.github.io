#!/usr/bin/env ruby
#
# 글의 '업데이트' 날짜(last_modified_at) = 그 글의 마지막 "본문 변경" 커밋 시각.
#
# front matter 의 메타 키(META_KEYS)만 바뀐 커밋은 건너뛴다 — 태그 정리·고정(pin)·description
# 보강 같은 일괄 메타 작업이 모든 글을 '방금 수정됨'으로 만들어 사이드바 "최근 업데이트"
# 순서를 망치지 않게. 판정은 커밋 메시지가 아니라 그 커밋 전후 파일 내용 비교다.
# - 글을 만든 커밋까지 내려가면 업데이트 표기를 붙이지 않는다(종전 "커밋 1개면 생략"과 같은 뜻).
# - 판정이 불가능하면(파싱 실패 등) 그 커밋을 본문 변경으로 본다 — 종전 동작 쪽으로 기운다.
# - 게시일(파일명 날짜) 이전 커밋은 업데이트로 치지 않는다(게시 전 작성 이력).
# - git 이 이력을 아예 못 내면(git 부재·커밋 안 된 글) 경고 한 줄을 남기고 표기 없이 간다.
#   얕은 클론은 경계 커밋이 1줄로 보여 경고 없이 '만든 커밋뿐'으로 처리된다 — 배포 CI 는 fetch-depth: 0 이라 해당 없음.
# - 비교 기준은 파일명 날짜 자정(+0900)이다 — 같은 날 게시 시각 이전 커밋은 업데이트로 남을 수 있다.
# - 파일 rename 은 따라가지 않는다(--follow 없음, 종전 훅과 같다).
# - 커밋 **제목 줄**에 SKIP_MARK([lastmod-skip])가 든 커밋도 건너뛴다 — 표기·링크·고지처럼 글 내용이 아닌
#   일괄 손질용. 본문은 안 본다(squash 본문엔 개별 커밋 메시지가 다 들어가 표식을 *설명*만 한 줄도 걸린다).
#   ⚠️ squash 머지 전용: PR 제목에 넣는다. merge commit·rebase 머지면 글을 고친 개별 커밋 제목엔 표식이 없어 안 먹힌다.
# 메타 키를 새로 쓰기 시작하면 META_KEYS 에 더한다 — 빠진 키의 일괄 변경은 전 글을 '업데이트'로 만든다.

require 'yaml'
require 'date'
require 'time'

module PostsLastmod
  META_KEYS = %w[
    tags categories description series series_order pin image published last_modified_at
    author math mermaid toc comments media_subpath
  ].freeze

  SKIP_MARK = '[lastmod-skip]'.freeze

  FRONT_MATTER = /\A---\s*\n(.*?)\n---[ \t]*(?:\n|\z)(.*)\z/m

  module_function

  # 로케일과 무관하게 UTF-8 로 읽는다(LANG=C 에서 한글 글 정규식이 깨져 판정이 꺼지던 것 방지).
  def git(source, *args)
    IO.popen(['git', '-C', source, *args], err: File::NULL, &:read).force_encoding(Encoding::UTF_8)
  end

  def split(text)
    m = FRONT_MATTER.match(text)
    return nil unless m
    fm = YAML.safe_load(m[1], permitted_classes: [Date, Time], aliases: true) || {}
    return nil unless fm.is_a?(Hash)
    [fm.reject { |k, _| META_KEYS.include?(k.to_s) }, m[2]]
  rescue StandardError
    nil
  end

  # 이 커밋이 그 파일에서 메타 키만 바꿨나
  def meta_only?(source, sha, path)
    before = git(source, 'show', "#{sha}^:#{path}")
    after = git(source, 'show', "#{sha}:#{path}")
    return false if before.empty? || after.empty?
    a = split(before)
    b = split(after)
    return false if a.nil? || b.nil?
    a == b
  end

  def lastmod(source, path, not_before = nil)
    log = git(source, 'log', '--format=%H%x09%ad%x09%s', '--date=iso', '--', path).lines.map(&:strip).reject(&:empty?)
    if log.empty?
      Jekyll.logger.warn('lastmod:', "git 이력 없음 — #{path} (업데이트 표기 생략)") if defined?(Jekyll.logger)
      return nil
    end
    return nil if log.size <= 1 # 만든 커밋뿐
    log[0...-1].each do |line| # 맨 끝 = 글을 만든 커밋
      sha, date, subject = line.split("\t", 3)
      next if subject.to_s.include?(SKIP_MARK)
      next if meta_only?(source, sha, path)
      return nil if not_before && Time.parse(date) < not_before # 게시 전 커밋
      return date
    end
    nil
  end
end

Jekyll::Hooks.register :posts, :post_init do |post|
  source = post.site.source
  rel = post.path.sub(%r{\A#{Regexp.escape(source)}/}, '')
  # post.date 는 부르지 않는다 — post_init 시점엔 front matter 전이라 부르는 순간 data['date'] 가 빌드 시각으로 고정된다.
  ymd = File.basename(rel)[/\A(\d{4}-\d{2}-\d{2})-/, 1]
  not_before = ymd ? Time.parse("#{ymd} 00:00:00 +0900") : nil
  date = PostsLastmod.lastmod(source, rel, not_before)
  post.data['last_modified_at'] = date if date
end
