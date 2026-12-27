# frozen_string_literal: true

# Builds /projects/<slug>/ pages from _data/projects.yml so that adding a
# project only requires editing the data file. Runs at build time and uses no
# external gems, so it works on Cloudflare Pages.
module Portfolio
  class ProjectPage < Jekyll::PageWithoutAFile
    def initialize(site, project)
      slug = project['slug'].to_s
      super(site, site.source, File.join('projects', slug), 'index.html')

      self.data = {
        'layout' => 'project',
        'title' => project['name'],
        'description' => project['summary'],
        'permalink' => "/projects/#{slug}/",
        'project' => project,
        'schema_type' => project['schema_type'] || 'CreativeWork',
        'search_type' => 'Project',
        'parent_title' => 'Projects',
        'parent_url' => '/projects/'
      }
      # Page-level social image and sitemap date come from the project entry.
      %w[image image_alt image_width image_height].each { |k| self.data[k] = project[k] if project[k] }
      self.data['last_modified_at'] = project['updated'].to_s if project['updated']
      self.content = ''
    end
  end

  class ProjectPagesGenerator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      projects = site.data['projects'] || []
      slugs = []
      projects.each do |project|
        %w[slug name category summary].each do |key|
          raise Jekyll::Errors::FatalException, "projects.yml: '#{project['name'] || '?'}' is missing '#{key}'" if project[key].to_s.strip.empty?
        end
        raise Jekyll::Errors::FatalException, "projects.yml: duplicate slug '#{project['slug']}'" if slugs.include?(project['slug'])

        raise Jekyll::Errors::FatalException, "projects.yml: '#{project['slug']}' is not a valid URL slug" unless project['slug'] =~ /\A[a-z0-9]+(-[a-z0-9]+)*\z/

        %w[image].each do |key|
          next unless project[key]

          raise Jekyll::Errors::FatalException, "projects.yml: '#{project['slug']}' #{key} #{project[key]} does not exist" unless File.exist?(File.join(site.source, project[key]))
          raise Jekyll::Errors::FatalException, "projects.yml: '#{project['slug']}' has an image but no image_alt" if project['image_alt'].to_s.empty?
        end
        Array(project['screenshots']).each do |shot|
          raise Jekyll::Errors::FatalException, "projects.yml: '#{project['slug']}' screenshot #{shot['src']} is missing or has no alt text" if shot['alt'].to_s.empty? || !File.exist?(File.join(site.source, shot['src'].to_s))
        end

        slugs << project['slug']
        project['schema_type'] ||= 'CreativeWork'
        site.pages << ProjectPage.new(site, project)
      end
    end
  end
end
