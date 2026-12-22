require "radiant/extension"

module RadiantNavigationTags
  class Engine < Rails::Engine
    include Radiant::Extension

    extension_name "Navigation Tags"
    description    "The r:nav tag: menus from the site's pages."
    version        RadiantNavigationTags::VERSION
    url            "https://github.com/dsatch/navigation_tags"

    config.to_prepare do
      ::Page.include(NavTags) unless ::Page < NavTags
    end
  end
end
