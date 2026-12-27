#!/usr/bin/env ruby
# frozen_string_literal: true

# Validates the generated site in _site/ (run after `jekyll build`).
# Standard library plus rexml only. Exits non-zero when any check fails.
#
#   bundle exec ruby scripts/validate_site.rb [path-to-site] [base-url]

require 'json'
require 'yaml'
require 'uri'
require 'date'
require 'time'
require 'rexml/document'

SITE = File.expand_path(ARGV[0] || '_site')
ROOT = File.expand_path('..', __dir__)
CONFIG = YAML.safe_load_file(File.join(ROOT, '_config.yml'), permitted_classes: [Date, Time])
BASE = (ARGV[1] || CONFIG['canonical_url']).chomp('/')

@errors = []
@warnings = []

def error(where, message)
  @errors << "#{where}: #{message}"
end

def warn_once(where, message)
  @warnings << "#{where}: #{message}"
end

def rel(path)
  path.sub("#{SITE}/", '')
end

# Maps a site-relative URL path to the file that serves it, or nil.
def resolve(path)
  clean = path.sub(%r{\A/}, '')
  candidates = [clean, File.join(clean, 'index.html'), "#{clean}.html"]
  candidates.map { |c| File.join(SITE, c) }.find { |f| File.file?(f) }
end

def attr(tag, name)
  tag[/\s#{name}\s*=\s*"([^"]*)"/i, 1] || tag[/\s#{name}\s*=\s*'([^']*)'/i, 1]
end

def unescape(text)
  text.to_s.gsub('&amp;', '&').gsub('&lt;', '<').gsub('&gt;', '>').gsub('&quot;', '"').gsub('&#39;', "'")
end

html_files = Dir.glob("#{SITE}/**/*.html").reject { |f| File.basename(f).start_with?('google') }
abort "No HTML found in #{SITE}. Run the Jekyll build first." if html_files.empty?

pages = {}
html_files.each do |file|
  html = File.read(file)
  head = html[%r{<head>.*?</head>}m] || ''
  name = rel(file)
  data = {
    file: file,
    html: html,
    title: unescape(head[%r{<title>(.*?)</title>}m, 1]),
    description: unescape(head[/<meta name="description" content="([^"]*)"/, 1]),
    canonical: head[/<link rel="canonical" href="([^"]*)"/, 1],
    robots: head[/<meta name="robots" content="([^"]*)"/, 1].to_s
  }
  data[:indexable] = !data[:robots].downcase.include?('noindex')
  pages[name] = data

  error(name, 'missing <html lang>') unless html =~ /<html[^>]*\slang="[a-z-]+"/i
  error(name, 'missing <title>') if data[:title].to_s.strip.empty?
  error(name, 'missing meta description') if data[:description].to_s.strip.empty?
  error(name, 'missing canonical link') if data[:canonical].to_s.empty?
  error(name, 'missing robots meta') if data[:robots].empty?
  error(name, "expected exactly one <h1>, found #{html.scan(/<h1[\s>]/).size}") unless html.scan(/<h1[\s>]/).size == 1

  # Canonical must be absolute https on the production host and match the page path.
  if data[:canonical]
    error(name, "canonical is not an absolute https URL: #{data[:canonical]}") unless data[:canonical].start_with?('https://')
    error(name, 'canonical points at localhost') if data[:canonical].include?('localhost')
    expected = name == 'index.html' ? "#{BASE}/" : "#{BASE}/#{name.sub(%r{index\.html\z}, '')}"
    error(name, "canonical #{data[:canonical]} does not match page URL #{expected}") if data[:indexable] && data[:canonical] != expected && name != '404.html'
  end

  # JSON-LD blocks must be valid JSON.
  html.scan(%r{<script type="application/ld\+json">(.*?)</script>}m).flatten.each do |block|
    json = JSON.parse(block)
    nodes = json['@graph'] || [json]
    types = nodes.map { |n| n['@type'] }.flatten
    data[:types] = (data[:types] || []) + types
    error(name, 'structured data contains Review or AggregateRating') if types.any? { |t| %w[Review AggregateRating].include?(t) }
    error(name, 'noindex page carries structured data') unless data[:indexable]
    nodes.each { |n| error(name, "node #{n['@type']} has an empty value") if n.values.any? { |v| v.is_a?(String) && v.strip.empty? } }
  rescue JSON::ParserError => e
    error(name, "invalid JSON-LD: #{e.message[0, 120]}")
  end

  # Images: alt, dimensions, existing file.
  html.scan(/<img\b[^>]*>/).each do |tag|
    src = attr(tag, 'src')
    error(name, "<img> without alt: #{src}") unless tag =~ /\salt\s*=/
    error(name, "<img> without width/height: #{src}") unless attr(tag, 'width') && attr(tag, 'height')
    next unless src && !src.start_with?('http', 'data:')

    path = src.start_with?('/') ? src : File.join('/', File.dirname(name), src)
    error(name, "missing image file #{src}") unless File.file?(File.join(SITE, path.split('?').first))
  end

  # Links.
  ids = html.scan(/\sid="([^"]+)"/).flatten
  html.scan(/<a\b[^>]*>/).each do |tag|
    href = attr(tag, 'href')
    next if href.nil? || href.empty?

    if tag =~ /target="_blank"/ && attr(tag, 'rel').to_s !~ /noopener/
      error(name, "target=_blank without rel=noopener: #{href}")
    end
    next if href =~ /\A(mailto:|tel:|javascript:)/

    if href.start_with?('#')
      error(name, "broken in-page anchor #{href}") unless href == '#' || ids.include?(href[1..])
      next
    end
    uri = begin
      URI.parse(unescape(href).strip.gsub(' ', '%20'))
    rescue URI::InvalidURIError
      error(name, "invalid URL #{href}")
      next
    end
    next if uri.host && !uri.host.then { |h| BASE.include?(h) }
    next if uri.scheme == 'http' && BASE.include?(uri.host.to_s) && error(name, "insecure internal link #{href}")

    target = uri.path.to_s
    target = File.join('/', File.dirname(name), target) unless target.start_with?('/')
    error(name, "broken internal link #{href}") unless resolve(target)
  end

  # Local CSS/JS referenced from <head>/<body> must exist.
  html.scan(/<(?:link|script)\b[^>]*(?:href|src)="(\/[^"]+)"/).flatten.each do |ref|
    error(name, "missing asset #{ref}") unless resolve(ref.split('?').first)
  end
end

# Uniqueness across indexable pages ------------------------------------------------
%i[title description canonical].each do |field|
  seen = Hash.new { |h, k| h[k] = [] }
  pages.each { |name, d| seen[d[field]] << name if d[:indexable] && d[field] }
  seen.each { |value, names| error(names.join(', '), "duplicate #{field}: #{value[0, 80]}") if names.size > 1 }
end

# Content expectations from source files ---------------------------------------------
today = Date.today
fm = lambda do |path|
  raw = File.read(path)
  raw =~ /\A---\s*\n(.*?)\n---/m ? YAML.safe_load(Regexp.last_match(1), permitted_classes: [Date, Time]) || {} : {}
end

Dir.glob(File.join(ROOT, '_posts', '*.md')).each do |path|
  data = fm.call(path)
  next if data['published'] == false

  date = File.basename(path)[/\A\d{4}-\d{2}-\d{2}/]
  next if Date.parse(date) > today

  slug = File.basename(path, '.md').sub(/\A\d{4}-\d{2}-\d{2}-/, '')
  page = pages["blog/#{slug}/index.html"]
  if page.nil?
    error("_posts/#{File.basename(path)}", "no generated page at /blog/#{slug}/")
    next
  end
  error("blog/#{slug}/", 'missing BlogPosting JSON-LD') unless Array(page[:types]).include?('BlogPosting')
  error("blog/#{slug}/", 'missing BreadcrumbList JSON-LD') unless Array(page[:types]).include?('BreadcrumbList')
  post_json = page[:html][%r{<script type="application/ld\+json">(.*?)</script>}m, 1]
  node = JSON.parse(post_json)['@graph'].find { |n| n['@type'] == 'BlogPosting' }
  if node
    %w[headline description image datePublished dateModified author publisher mainEntityOfPage url articleSection keywords inLanguage].each do |k|
      error("blog/#{slug}/", "BlogPosting missing #{k}") if node[k].nil? || node[k].to_s.strip.empty?
    end
    error("blog/#{slug}/", 'BlogPosting headline does not match the article title') unless unescape(page[:title]).start_with?(node['headline'][0, 30])
  end
  Array(data['categories']).each { |c| error("blog/#{slug}/", "missing category page for #{c}") unless pages.key?("categories/#{c.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/\A-|-\z/, '')}/index.html") }
  Array(data['tags']).each { |t| error("blog/#{slug}/", "missing tag page for #{t}") unless pages.key?("tags/#{t.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/\A-|-\z/, '')}/index.html") }
end

pages.each do |name, d|
  next unless Array(d[:types]).include?('BlogPosting')

  error(name, 'BlogPosting on a page that is not a blog article') unless name.start_with?('blog/') && name != 'blog/index.html' && !name.start_with?('blog/page/')
end

(YAML.safe_load_file(File.join(ROOT, '_data/projects.yml'), permitted_classes: [Date, Time]) || []).each do |project|
  page = pages["projects/#{project['slug']}/index.html"]
  error("projects/#{project['slug']}/", 'missing project page') unless page
  error("projects/#{project['slug']}/", 'missing CreativeWork/SoftwareApplication JSON-LD') if page && (Array(page[:types]) & %w[CreativeWork SoftwareApplication WebApplication]).empty?
end

Dir.glob(File.join(ROOT, '_products', '*.md')).each do |path|
  slug = File.basename(path, '.md')
  page = pages["products/#{slug}/index.html"]
  error("products/#{slug}/", 'missing product page') unless page
  error("products/#{slug}/", 'missing SoftwareApplication/WebApplication JSON-LD') if page && (Array(page[:types]) & %w[SoftwareApplication WebApplication]).empty?
end

# Sitemap -----------------------------------------------------------------------------
sitemap_path = File.join(SITE, 'sitemap.xml')
sitemap_urls = []
if File.file?(sitemap_path)
  begin
    doc = REXML::Document.new(File.read(sitemap_path))
    sitemap_urls = REXML::XPath.match(doc, '//*[local-name()="url"]/*[local-name()="loc"]').map { |e| e.text.to_s.strip }
    error('sitemap.xml', 'duplicate URLs') unless sitemap_urls.uniq.size == sitemap_urls.size
    sitemap_urls.each do |url|
      error('sitemap.xml', "not an absolute https URL on #{BASE}: #{url}") unless url.start_with?("#{BASE}/")
      file = resolve(url.sub(BASE, ''))
      error('sitemap.xml', "URL does not exist in the build: #{url}") unless file
      page = file && pages[rel(file)]
      error('sitemap.xml', "lists a noindex page: #{url}") if page && !page[:indexable]
      error('sitemap.xml', "lists #{url} but its canonical is #{page[:canonical]}") if page && page[:canonical] != url
    end
    REXML::XPath.match(doc, '//*[local-name()="lastmod"]').each do |e|
      error('sitemap.xml', "invalid lastmod #{e.text}") unless (Time.iso8601(e.text) rescue false)
    end
  rescue REXML::ParseException => e
    error('sitemap.xml', "invalid XML: #{e.message[0, 120]}")
  end
  pages.each do |name, d|
    next unless d[:indexable]
    next if name.start_with?('blog/page/') # paginated listings are reached by links

    error('sitemap.xml', "indexable page missing from sitemap: #{d[:canonical]}") unless sitemap_urls.include?(d[:canonical])
  end
else
  error('sitemap.xml', 'missing')
end

# robots.txt, feed, search index, llms --------------------------------------------------
robots = File.read(File.join(SITE, 'robots.txt')) rescue ''
error('robots.txt', "missing 'Sitemap: #{BASE}/sitemap.xml'") unless robots.include?("Sitemap: #{BASE}/sitemap.xml")
error('robots.txt', 'blocks the whole site') if robots =~ /^Disallow:\s*\/\s*$/
error('robots.txt', 'blocks assets') if robots =~ %r{^Disallow:.*(assets|\.css|\.js)}

begin
  feed = REXML::Document.new(File.read(File.join(SITE, 'feed.xml')))
  entries = REXML::XPath.match(feed, '//*[local-name()="entry"]').size
  published = Dir.glob(File.join(SITE, 'blog', '*', 'index.html')).size
  error('feed.xml', "has #{entries} entries for #{published} articles") if entries != [published, 20].min
rescue StandardError => e
  error('feed.xml', "invalid: #{e.message[0, 120]}")
end

begin
  index = JSON.parse(File.read(File.join(SITE, 'search.json')))
  index.each do |item|
    error('search.json', "entry '#{item['t']}' has an empty field") if %w[t u d k].any? { |k| item[k].to_s.strip.empty? }
    error('search.json', "entry links to a missing page: #{item['u']}") unless resolve(item['u'])
  end
rescue StandardError => e
  error('search.json', "invalid: #{e.message[0, 120]}")
end

%w[llms.txt llms-full.txt agents.md].each do |file|
  path = File.join(SITE, file)
  unless File.file?(path)
    error(file, 'missing')
    next
  end
  text = File.read(path)
  error(file, 'contains unrendered Liquid') if text.include?('{{') || text.include?('{%')
  error(file, 'contains localhost') if text.include?('localhost')
  text.scan(%r{\]\((https://[^)]+)\)}).flatten.each do |url|
    next unless url.start_with?(BASE)

    error(file, "links to missing page #{url}") unless resolve(URI.parse(url).path)
  end
end
error('.well-known/security.txt', 'missing') unless File.file?(File.join(SITE, '.well-known', 'security.txt'))
error('404.html', 'missing') unless File.file?(File.join(SITE, '404.html'))
error('404.html', 'should be noindex') if pages['404.html'] && pages['404.html'][:indexable]

indexable = pages.count { |_, d| d[:indexable] }
puts "Checked #{pages.size} HTML pages (#{indexable} indexable), #{sitemap_urls.size} sitemap URLs."
@warnings.each { |w| puts "warning: #{w}" }
if @errors.empty?
  puts 'OK: all site checks passed.'
else
  puts "FAILED: #{@errors.size} problem(s)"
  @errors.each { |e| puts "  - #{e}" }
  exit 1
end
