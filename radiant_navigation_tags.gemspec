require_relative "lib/radiant_navigation_tags/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_navigation_tags"
  spec.version     = RadiantNavigationTags::VERSION
  spec.authors     = [ "Benny Degezelle", "Marty Haught", "Ryan Heneise", "Dean Satchell" ]
  spec.homepage    = "https://github.com/dsatch/navigation_tags"
  spec.summary     = "Navigation menus from a Radiant site's pages"
  spec.description = "Radiant CMS extension with the r:nav Radius tag, which makes a menu, as nested lists, from the site's pages."
  spec.license     = "MIT"

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.add_dependency "radiant"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db}/**/*", "lib/**/*", "LICENSE", "README.md"]
  end
end
