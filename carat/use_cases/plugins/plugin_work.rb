module Carat
  module UseCases
    # The work a plugin has in flight that is not one of its tasks: the base
    # the registry asks to cancel all of a plugin's work as the plugin is
    # disabled or deactivated, beside the plugin's tasks. It cancels
    # nothing; a family of requests that holds work of its own (the
    # container requests) is one and overrides cancel_all. It lives in a
    # file with no requires so the registry can name it, as the families
    # require the router, which requires the registry.
    class PluginWork
      # Cancels everything the named plugin has in flight here.
      #: (String) -> void
      def cancel_all(owner)
        nil
      end
    end
  end
end
