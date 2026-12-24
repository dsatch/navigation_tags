module RadiantNavigationTags
  # In ::Page: r:nav.
  module NavTags
    include Radiant::Taggable

    class NavTagError < StandardError; end

    desc %{
      Renders a navigation menu, as a list of links. Walks down the page tree, opening it up to the current page.

      *Usage:*

      <pre><code><r:nav [id="subnav"] [root="/products"] [prepend_urls="/,/about-us/contact"]
        [append_urls="/about-us,http://example.com;Other site"] [labels="/:Home,/about-us/contact:Contact us"]
        [depth="2"] [expand_all="true"] /></code></pre>

      *Attributes:*

      * @root@: where to start building the menu from, such as "/products" for a menu of what's below it. Defaults to "/". It can also go between the tags: @<r:nav><r:url /></r:nav>@.
      * @depth@: defaults to 1, which means no lists within the list. Use 2 or more for those.
      * @expand_all@: opens every page's list, not only the ones the current page is in.
      * @prepend_urls@, @append_urls@: addresses to add before or after the others, separated by commas. For another site's, a label can follow after a semicolon, as in @http://example.com;Other site@.
      * @labels@: link texts for given pages. Otherwise it's the page's breadcrumb.
      * @ids_for_lis@: gives each li an id, its slug after nav_.
      * @ids_for_links@: gives each link an id, its slug after link_.
      * @first_set@: leaves out the "first" class.
      * @id@, @class@ and others go on the list.

      A page with a part called no-map is left out, with those below it.
    }
    tag "nav" do |tag|
      root_url = tag.attr.delete("root") || "/"
      root_url = tag.expand if tag.double?
      root = NavTags.page_at(root_url)
      raise NavTagError, "No page found at \"#{root_url}\" to build navigation from." unless root

      depth = tag.attr.delete("depth") || 1
      menu = Menu.new(tag.locals.page, **Menu::OPTIONS.to_h { [_1.to_sym, tag.attr.delete(_1)] })
      tag.locals.nav_menu = menu

      items = menu.items_for(menu.prepend_urls)
      root.children.each { |child| items << tag.render("sub-nav", page: child, depth: depth.to_i - 1) }
      items.concat(menu.items_for(menu.append_urls))
      "<ul#{Menu.attributes(tag.attr)}>\n#{items.join}\n</ul>"
    end

    # A page in the menu and those below it. For r:nav's own use.
    desc %{
      Renders one page of a menu and the pages below it, for @<r:nav />@. It isn't for use on
      its own, and renders nothing there.

      *Usage:*

      <pre><code><r:nav depth="2" /></code></pre>
    }
    tag "sub-nav" do |tag|
      menu, page = tag.locals.nav_menu, tag.attr[:page]
      next unless menu && page

      menu.branch(page, tag.attr[:depth]) { |child, depth| tag.render("sub-nav", page: child, depth:) }
    end

    # The page there, or nil. Radiant gives the site's "file not found" page
    # for an address without one.
    def self.page_at(path)
      page = ::Page.find_by_path(path.to_s.strip)
      page unless page.is_a?(::FileNotFoundPage)
    end
  end
end
