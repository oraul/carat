# Generated from config/plugins.caratrc by bin/carat-gen-config.rb.
# Do not edit. Change config/plugins.caratrc and run: spin run carat-gen-config
require_relative "../plugin_api"
require_relative "explorer/plugin"
require_relative "ruby/plugin"
require_relative "finder/plugin"
require_relative "git_signs/plugin"
require_relative "git/plugin"
require_relative "containers/plugin"
require_relative "dockerfile/plugin"

module Carat
  module Plugins
    # The built-in compiled plugins in registry order, one constructor
    # call each, so the compiler sees a fixed list.
    module Registry
      NAMES = ["explorer", "ruby", "finder", "git_signs", "git", "containers", "dockerfile"]

      #: () -> Array[untyped] # the plugin list is the generated registry's
      def self.all
        list = []
        list << Carat::Plugins::Explorer::Plugin.new
        list << Carat::Plugins::Ruby::Plugin.new
        list << Carat::Plugins::Finder::Plugin.new
        list << Carat::Plugins::GitSigns::Plugin.new
        list << Carat::Plugins::Git::Plugin.new
        list << Carat::Plugins::Containers::Plugin.new
        list << Carat::Plugins::Dockerfile::Plugin.new
        list
      end
    end
  end
end
