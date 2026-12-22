require "test_helper"
require "ostruct"

class NavTagsTest < ActiveSupport::TestCase
  include TestPages

  # The old extension's own code, as r:old-nav, on today's Radiant.
  module Old
    include Radiant::Taggable
    def self.escape_once(text) = ERB::Util.html_escape_once(text)
    old = File.read(File.expand_path("../legacy/lib/navigation_tags.rb", __dir__))
    old = old[/class NavTagError.*(?=^end)/m].gsub("'sub-nav'", "'old-sub-nav'").sub('tag "sub-nav"', 'tag "old-sub-nav"').sub('tag "nav"', 'tag "old-nav"')
    # What today's Ruby and Rails need: strings that may change, and Rails 2's
    # tag_options in place of Rails 8's private one.
    old = old.gsub(".eql? ", ".eql?").gsub('.eql?"FileNotFoundPage"', '.eql?("FileNotFoundPage")')
             .sub("tag_options = tag_options(html_options)", "tag_options = old_attributes(html_options)")
             .sub('result = ""', 'result = +""').sub('rr = ""', 'rr = +""').gsub("starts_with?", "start_with?")
             .gsub("escape_once(", "Old.escape_once(")
    module_eval(old)
    def old_attributes(attributes) = attributes.sort.map { |key, value| %( #{key}="#{Old.escape_once(value)}") }.join
  end
  Page.include(Old)

  setup do
    @home = page("Home", slug: "/")
    @about = page("About", parent: @home)
    @contact = page("Contact us", parent: @about, slug: "contact")
    @map = page("Map", parent: @contact)
    @blog = page("Blog & news", parent: @home, slug: "blog")
    @first = page("First", parent: @blog)
    page("Second", parent: @blog)
    @hidden = page("Hidden", parent: @home, "no-map": "yes")
    page("Below hidden", parent: @hidden)
    page("Draft", parent: @home, status: "draft")
    page("Missing", parent: @home, class_name: "FileNotFoundPage")
    @catalog = page("Catalog", parent: @home)
  end

  def nav(on, attributes = "") = render_tags(on, "<r:nav #{attributes} />")

  # Without the spaces and lines between elements.
  def packed(html) = html.gsub(/\s*(<[^>]*>)\s*/, '')

  def links(html) = Nokogiri::HTML5.fragment(html).css("a").map(&:text)

  test "the same menus as the old tag, from every page" do
    options = ["", 'depth="2"', 'depth="3"', 'depth="3" expand_all="true"', 'depth="2" expand_all="true" ids_for_lis="true" ids_for_links="true"',
               'root="/about" depth="2"', 'root="/catalog"', 'id="menu" class="a b" data-x="1 & 2"', 'first_set="true" depth="2"',
               'prepend_urls="/" append_urls="/about/contact,/blog"', 'labels="/about/:About <us>,/blog/:News" depth="2"',
               'prepend_urls="/" labels="/:Start" ids_for_links="true" ids_for_lis="true"']
    [@home, @about, @contact, @map, @blog, @first, @catalog].each do |on|
      options.each do |option|
        assert_equal packed(render_tags(on, "<r:old-nav #{option} />")), packed(nav(on, option)), "#{on.title}: #{option}"
      end
      assert_equal packed(render_tags(on, "<r:old-nav>/about</r:old-nav>")), packed(render_tags(on, "<r:nav>/about</r:nav>"))
    end
  end

  test "opens the pages the current one is in" do
    assert_equal ["About", "Blog & news", "Catalog"], links(nav(@contact))
    assert_equal ["About", "Contact us", "Blog & news", "Catalog"], links(nav(@contact, 'depth="2"'))
    assert_equal ["About", "Contact us", "Map", "Blog & news", "Catalog"], links(nav(@contact, 'depth="3"'))
    list = Nokogiri::HTML5.fragment(nav(@contact, 'depth="2"'))
    classes = ->(path) { list.at_css("a[href='#{path}']").parent["class"] }
    assert_equal "has_children parent_of_current first", classes["/about/"]
    assert_equal "current has_children first", classes["/about/contact/"]
    assert_equal "has_children", classes["/blog/"]
    assert_nil classes["/catalog/"]
  end

  test "links to other sites, with their labels" do
    html = nav(@home, 'append_urls="/about,http://example.com;Other site,https://example.org" labels="https://example.org:Another"')
    assert_includes html, %(<li class="external"><a href="http://example.com">Other site</a></li><li class="external"><a href="https://example.org">Another</a></li>)
    assert_includes nav(@home, 'prepend_urls="http://example.com"'), %(<li class="external first"><a href="http://example.com">example.com</a></li>)
    assert_includes nav(@home, 'append_urls="http://example.com;Other site" ids_for_lis="true" ids_for_links="true"'),
                    %(<li class="external" id="nav_other-site"><a href="http://example.com" id="link_other-site">Other site</a></li>)
  end

  test "two menus on a page don't affect each other" do
    assert_equal nav(@about) + nav(@about, 'depth="2"'), render_tags(@about, '<r:nav /><r:nav depth="2" />')
  end

  test "a root that isn't there" do
    error = assert_raises(RadiantNavigationTags::NavTags::NavTagError) { nav(@home, 'root="/nowhere"') }
    assert_equal 'No page found at "/nowhere" to build navigation from.', error.message
  end

  test "the tag is described in the list of tags" do
    assert_match(/navigation menu/, Page.tag_descriptions["nav"])
  end
end
