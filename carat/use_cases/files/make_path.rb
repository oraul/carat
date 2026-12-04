require_relative "../../plugin_api"
require_relative "../../domain/path_policy"
require_relative "../../ports/file_port"
require_relative "../outcome"
require_relative "probe_path"
require_relative "resolve_inside"

module Carat
  module UseCases
    # Creates an empty file, or a directory, at a path inside a root, after
    # every check passed, with the message of the first one that did not:
    # a usable name, the path strictly inside the root, the target absent,
    # its parent a directory, and that parent, with every symbolic link
    # resolved, the root or inside it, both resolved, so a link inside the
    # tree that leads out of it is never created through. The entry is
    # made by the port's create_within, which checks again the directory
    # it acts in, held by a descriptor, so a parent or any directory above
    # it swapped for a link after the checks is refused, and which
    # creates a file exclusively, so a link planted at the target is
    # refused, not written through. Paths are resolved against the
    # working directory and shown relative to it in messages.
    class MakePath
      attr_reader :files #: Ports::FilePort
      attr_reader :probe_path #: ProbePath
      attr_reader :resolve_inside #: ResolveInside

      #: (files: Ports::FilePort, probe_path: ProbePath, resolve_inside: ResolveInside) -> void
      def initialize(files:, probe_path:, resolve_inside:)
        @files = files
        @probe_path = probe_path
        @resolve_inside = resolve_inside
      end

      #: (String, String, bool) -> Outcome
      def call(root, path, directory)
        here = @files.cwd
        base = PluginApi::Paths.absolute(here, root)
        target = PluginApi::Paths.absolute(here, path)
        problem = Domain::PathPolicy.create_problem(path)
        return Outcome.failure(problem) unless problem.empty?
        return Outcome.failure("Outside the tree root: #{Domain::PathPolicy.shown(here, target)}") unless Domain::PathPolicy.inside?(base, target)
        return Outcome.failure("Already exists: #{Domain::PathPolicy.shown(here, target)}") if @probe_path.call(target).exists
        parent = PluginApi::Paths.dirname(target)
        return Outcome.failure("No such directory: #{Domain::PathPolicy.shown(here, parent)}") unless @probe_path.call(parent).directory
        resolved = @resolve_inside.call(base, parent, target)
        return resolved unless resolved.ok
        made = false
        begin
          made = @files.create_within(base, parent, PluginApi::Paths.basename(target), directory)
        rescue StandardError => error
          return Outcome.failure(error.message)
        end
        return Outcome.failure("Outside the tree root: #{Domain::PathPolicy.shown(here, target)}") unless made
        Outcome.success("")
      end
    end
  end
end
