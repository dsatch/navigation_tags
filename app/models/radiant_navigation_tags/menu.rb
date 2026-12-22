module RadiantNavigationTags
  # One r:nav: its options, and the list items it makes for pages and links.
  class Menu
    OPTIONS = %w[ids_for_lis ids_for_links expand_all first_set prepend_urls append_urls labels].freeze

    attr_reader :prepend_urls, :append_urls

    def initialize(current_page, ids_for_lis: nil, ids_for_links: nil, expand_all: nil, first_set: nil,
                   prepend_urls: nil, append_urls: nil, labels: nil)
      @current_page, @ids_for_lis, @ids_for_links, @expand_all = current_page, ids_for_lis, ids_for_links, expand_all
      @prepend_urls, @append_urls = prepend_urls, append_urls
      @labels = labels.to_s.split(",").to_h { split_label(_1.strip) }
      # Whether the list being made has its first item.
      @first_set = first_set
    end

    # Attributes as Rails 2 wrote them: by name, what's escaped already left so.
    def self.attributes(attributes)
      attributes.map { |key, value| [key.to_s, value] }.sort.map { |key, value| %( #{key}="#{ERB::Util.html_escape_once(value)}") }.join
    end

    # Items for the addresses in prepend_urls and append_urls.
    def items_for(urls)
      urls.to_s.split(",").map(&:strip).compact_blank.map do |url|
        page = NavTags.page_at(url)
        page ? "<li#{page_attributes(page)}>#{page_link(page)}</li>" : external_item(url)
      end
    end

    # A page's item. Yields each page below that's to be in a list within it.
    def branch(page, depth)
      return if depth.negative? || hidden?(page)

      item = "<li#{page_attributes(page)}>\n      #{page_link(page)}\n"
      if depth.positive? && open?(page)
        @first_set = false
        list = page.children.reject { hidden?(_1) }.map { |child| yield child, depth - 1 }.join
        item << "<ul>\n#{list}</ul>\n" unless list.empty?
      end
      item << "</li>\n"
    end

    private

    def hidden?(page)
      page.virtual? || !page.published? || page.is_a?(::FileNotFoundPage) || page.part("no-map").present?
    end

    def open?(page)
      page.children.any? && page.class_name != "ArchivePage" && (@expand_all || @current_page.path.start_with?(page.path))
    end

    def page_attributes(page)
      current = @current_page == page
      above = !current && page.parent && @current_page.path.start_with?(page.path)
      item_attributes(page.slug, ("current" if current), ("has_children" if page.children.any?), ("parent_of_current" if above))
    end

    def item_attributes(id, *classes)
      classes << "first" unless @first_set
      @first_set = true
      classes = classes.compact.join(" ")
      self.class.attributes({ class: classes.presence, id: ("nav_#{id}" if @ids_for_lis) }.compact)
    end

    def page_link(page)
      link(page.path, @labels[page.path] || page.breadcrumb, page.slug == "/" ? "home" : page.slug)
    end

    # A link to another site: its address, and maybe a label after a semicolon.
    def external_item(text)
      url, label = text.split(";", 2)
      label = label.presence || @labels[url] || url.delete_prefix("http://")
      id = label.to_slug
      "<li#{item_attributes(id, "external")}>#{link(url, label, id)}</li>"
    end

    def link(url, label, id)
      %(<a#{self.class.attributes({ href: url, id: ("link_#{id}" if @ids_for_links) }.compact)}>#{ERB::Util.html_escape_once(label)}</a>)
    end

    # "/about:About us", or "http://example.com:Other site".
    def split_label(text)
      address = text[%r{\Ahttps?://[^:]*}] || text[/\A[^:]*/]
      [address, text.delete_prefix(address).delete_prefix(":")]
    end
  end
end
