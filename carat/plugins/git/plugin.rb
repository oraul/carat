require_relative "../../plugin_api"
require_relative "status_reader"

module Carat
  module Plugins
    module Git
      # The git tools of the editor: the changed files of the working tree
      # read from `git status --porcelain -z --untracked-files=all` by
      # StatusReader. Every git process the plugin starts is a program task
      # of the host, run on the async port, never a blocking request, and
      # git's output, names included, is untrusted text. Its panel, its
      # staging, and its commands are added as the change delivers them.
      class Plugin < Carat::PluginApi::Plugin
        NAME = "git"

        # @rbs @host: Carat::PluginApi::Host?

        #: () -> void
        def initialize
          @host = nil
        end

        # Returns the manifest: default bindings and options are
        # configuration lines here, so the user's configuration wins.
        # @rbs skip
        def manifest
          Carat::PluginApi::Manifest.new(name: NAME, version: "0.1.0", api_version: Carat::PluginApi::VERSION, actions: {}, commands: {}, bindings: [], events: [], options: [], option_types: {}, filetypes: [])
        end

        # Called at the first idle after the first frame, since the plugin
        # declares no action, ex command, or filetype yet.
        #: (Carat::PluginApi::Host) -> void
        def activate(host)
          @host = host
        end

        #: () -> void
        def deactivate
          @host = nil
        end
      end
    end
  end
end
