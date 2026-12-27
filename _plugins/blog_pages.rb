# frozen_string_literal: true

# Generates the blog listing (with pagination), category, tag and author pages
# from published posts. Publishing a post is enough: every archive updates on
# the next build.
module Portfolio
  class ArchivePage < Jekyll::PageWithoutAFile
    def initialize(site, dir, data)
      super(site, site.source, dir, 'index.html')
      self.data = { 'sitemap' => true, 'search_exclude' => true }.merge(data)
      self.content = ''
    end
  end

  class BlogPagesGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      @site = site
      @posts = site.posts.docs.sort_by(&:date).reverse
      @featured = @posts.select { |post| post.data['featured'] }.first(2)
      paginate
      taxonomy('categories', 'Category', 'category')
      taxonomy('tags', 'Tag', 'tag')
      authors
    end

    private

    def newest(posts)
      posts.map { |p| (p.data['last_modified_at'] || p.date)&.to_time }.compact.max
    end

    def paginate
      per_page = (@site.config.dig('blog', 'per_page') || 6).to_i
      # Featured articles are shown above the list on page 1, so the paginated
      # list holds the remaining articles and nothing appears twice.
      listed = @posts - @featured
      pages = listed.each_slice(per_page).to_a
      pages = [[]] if pages.empty?
      total = pages.size
      url_for = ->(n) { n == 1 ? '/blog/' : "/blog/page/#{n}/" }

      pages.each_with_index do |posts, index|
        n = index + 1
        data = {
          'layout' => 'blog',
          'title' => n == 1 ? 'Blog' : "Blog, page #{n}",
          'heading' => 'Blog',
          'seo_title' => n == 1 ? "Blog | #{@site.config['title']}" : "Blog, page #{n} of #{total} | #{@site.config['title']}",
          'description' => @site.config.dig('blog', 'description'),
          'permalink' => url_for.call(n),
          'lead' => 'Notes on software engineering, web development and building digital products.',
          'schema_type' => 'CollectionPage',
          'search_exclude' => n != 1,
          'sitemap' => n == 1,
          'last_modified_at' => newest(@posts),
          'paginator' => {
            'page' => n, 'total_pages' => total, 'total_posts' => @posts.size, 'posts' => posts, 'featured' => @featured,
            'previous_url' => n > 1 ? url_for.call(n - 1) : nil,
            'next_url' => n < total ? url_for.call(n + 1) : nil
          }
        }
        data['description'] = "#{data['description']} Page #{n}." if n > 1
        @site.pages << ArchivePage.new(@site, n == 1 ? 'blog' : "blog/page/#{n}", data)
      end
    end

    def taxonomy(kind, label, singular)
      groups = Hash.new { |h, k| h[k] = [] }
      @posts.each { |post| Array(post.data[kind]).each { |name| groups[name.to_s] << post } }

      slugs = {}
      groups.each do |name, posts|
        slug = Jekyll::Utils.slugify(name)
        Errors.fail!("#{label} '#{name}' produces an empty slug") if slug.to_s.empty?
        Errors.fail!("#{label}s '#{name}' and '#{slugs[slug]}' share the URL slug '#{slug}'") if slugs[slug] && slugs[slug] != name

        slugs[slug] = name
        noun = posts.size == 1 ? 'article' : 'articles'
        @site.pages << ArchivePage.new(@site, "#{kind}/#{slug}", {
          'layout' => 'archive',
          'title' => "#{label}: #{name}",
          'heading' => name,
          'seo_title' => "#{name}: #{noun} on #{@site.config['title']}'s blog",
          'description' => "#{posts.size} #{noun} filed under #{name} on the #{@site.config['title']} blog.",
          'permalink' => "/#{kind}/#{slug}/",
          'archive_kind' => singular,
          'archive_posts' => posts,
          'nav_url' => '/blog/',
          'parent_title' => kind.capitalize,
          'parent_url' => "/#{kind}/",
          'schema_type' => 'CollectionPage',
          'last_modified_at' => newest(posts)
        })
      end
    end

    def authors
      (@site.data['authors'] || []).each do |author|
        posts = @posts.select { |post| post.data['author'] == author['name'] }
        @site.pages << ArchivePage.new(@site, "authors/#{author['slug']}", {
          'layout' => 'archive',
          'title' => author['name'],
          'heading' => author['name'],
          'seo_title' => "#{author['name']}, author | #{@site.config['title']}",
          'description' => author['bio'],
          'permalink' => "/authors/#{author['slug']}/",
          'archive_kind' => 'author',
          'archive_author' => author,
          'archive_posts' => posts,
          'nav_url' => '/blog/',
          'parent_title' => 'Blog',
          'parent_url' => '/blog/',
          'schema_type' => 'ProfilePage',
          'last_modified_at' => newest(posts)
        })
      end
    end
  end
end
