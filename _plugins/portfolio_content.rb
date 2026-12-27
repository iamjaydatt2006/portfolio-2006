# frozen_string_literal: true

require 'cgi'

# Build-time helpers for the blog, product and project systems. No external
# gems are used, so the site builds unchanged on Cloudflare Pages and GitHub
# Actions.
module Portfolio
  module Errors
    def self.fail!(message)
      raise Jekyll::Errors::FatalException, message
    end
  end

  # Liquid filters -----------------------------------------------------------
  module Filters
    # Minutes needed to read the given text (HTML is stripped first).
    def reading_time(input, words_per_minute = 200)
      text = input.to_s.gsub(/<[^>]*>/, ' ')
      words = text.scan(/[[:alnum:]'’-]+/).size
      [(words / words_per_minute.to_f).ceil, 1].max
    end

    def word_total(input)
      input.to_s.gsub(/<[^>]*>/, ' ').scan(/[[:alnum:]'’-]+/).size
    end

    # Builds a table of contents (h2/h3) from rendered article HTML. Returns
    # an empty string when there are fewer than `minimum` headings.
    def toc(html, minimum = 3)
      entries = html.to_s.scan(%r{<h([23])\s+id="([^"]+)"[^>]*>(.*?)</h\1>}m).map do |level, id, inner|
        text = CGI.unescapeHTML(inner.gsub(/<[^>]*>/, '')).strip
        [level.to_i, id, text]
      end
      return '' if entries.size < minimum

      items = entries.map do |level, id, text|
        %(<li class="toc__item toc__item--h#{level}"><a href="##{CGI.escapeHTML(id)}">#{CGI.escapeHTML(text)}</a></li>)
      end
      %(<ol class="toc__list">#{items.join}</ol>)
    end

    # Related items ranked by shared values of `keys` (comma separated front
    # matter keys, e.g. "tags,categories"). Works for documents and hashes.
    # Remaining slots are filled with the other items when `fill` is true.
    def related_content(candidates, current, keys, limit = 3, fill = true)
      key_list = keys.to_s.split(',').map(&:strip)
      values = ->(item) { key_list.flat_map { |k| Array(item[k]) }.map { |v| v.to_s.downcase } }
      identity = ->(item) { (item['slug'] || item['url']).to_s }
      mine = values.call(current)
      me = identity.call(current)

      scored = Array(candidates).each_with_index.reject { |item, _| identity.call(item) == me }.map do |item, index|
        [(values.call(item) & mine).size, index, item]
      end
      ranked = scored.select { |score, _, _| score.positive? }.sort_by { |score, index, _| [-score, index] }
      ranked += scored.select { |score, _, _| score.zero? } if fill
      ranked.first(limit.to_i).map(&:last)
    end

    # Unique, sorted values of a key (string or array) across items.
    def collect_values(items, key)
      Array(items).flat_map { |item| Array(item[key]) }.map(&:to_s).reject(&:empty?).uniq.sort_by(&:downcase)
    end

    def lowercase_join(input)
      Array(input).map { |v| v.to_s.downcase }.join('|')
    end

    def iso_date(input)
      return '' if input.nil? || input.to_s.empty?

      time = input.respond_to?(:strftime) ? input : Time.parse(input.to_s)
      time.strftime('%Y-%m-%dT%H:%M:%S%:z')
    rescue ArgumentError
      ''
    end
  end
  Liquid::Template.register_filter(Filters)

  # Post-processing of rendered Markdown --------------------------------------
  module Content
    TABLE = %r{<table(?:\s[^>]*)?>.*?</table>}m.freeze

    def self.enhance(html)
      html = html.gsub(TABLE) do |table|
        %(<div class="table-wrap" role="region" aria-label="Scrollable table" tabindex="0">#{table}</div>)
      end
      html = html.gsub('<pre class="highlight">', '<pre class="highlight" tabindex="0">')
      html.gsub(/<img\b(?![^>]*\bloading=)([^>]*?)(\s*\/?)>/) { %(<img#{Regexp.last_match(1)} loading="lazy" decoding="async"#{Regexp.last_match(2)}>) }
    end
  end

  Jekyll::Hooks.register :documents, :post_convert do |doc|
    doc.content = Content.enhance(doc.content) if %w[posts products].include?(doc.collection.label)
  end

  # Front matter validation (fails the build with a readable message) ---------
  Jekyll::Hooks.register :site, :post_read do |site|
    authors = (site.data['authors'] || []).map { |a| a['name'] }
    projects = (site.data['projects'] || []).map { |p| p['slug'] }

    site.posts.docs.each do |post|
      where = "_posts/#{File.basename(post.path)}"
      %w[title description].each do |key|
        Errors.fail!("#{where}: front matter '#{key}' is required") if post.data[key].to_s.strip.empty?
      end
      Errors.fail!("#{where}: at least one category is required") if Array(post.data['categories']).empty?
      Errors.fail!("#{where}: 'image' needs an 'image_alt' description") if post.data['image'] && post.data['image_alt'].to_s.strip.empty?
      Errors.fail!("#{where}: 'image' needs 'image_width' and 'image_height'") if post.data['image'] && !(post.data['image_width'] && post.data['image_height'])
      Errors.fail!("#{where}: image '#{post.data['image']}' does not exist") if post.data['image'] && !File.exist?(File.join(site.source, post.data['image']))
      Errors.fail!("#{where}: author '#{post.data['author']}' is not listed in _data/authors.yml") unless authors.include?(post.data['author'])
      Jekyll.logger.warn 'Content:', "#{where}: description is #{post.data['description'].length} characters (aim for 70-160)" unless (50..170).cover?(post.data['description'].length)
    end

    (site.collections['products']&.docs || []).each do |product|
      where = "_products/#{File.basename(product.path)}"
      %w[title description category status].each do |key|
        Errors.fail!("#{where}: front matter '#{key}' is required") if product.data[key].to_s.strip.empty?
      end
      if product.data['project'] && !projects.include?(product.data['project'])
        Errors.fail!("#{where}: 'project: #{product.data['project']}' does not match any slug in _data/projects.yml")
      end
      %w[logo image].each do |key|
        path = product.data[key]
        Errors.fail!("#{where}: #{key} '#{path}' does not exist") if path && !File.exist?(File.join(site.source, path))
      end
      Errors.fail!("#{where}: 'image' needs an 'image_alt'") if product.data['image'] && product.data['image_alt'].to_s.strip.empty?
      Array(product.data['screenshots']).each do |shot|
        Errors.fail!("#{where}: screenshot '#{shot['src']}' is missing or has no alt text") if shot['src'].to_s.empty? || shot['alt'].to_s.empty? || !File.exist?(File.join(site.source, shot['src']))
      end
    end
  end
end
