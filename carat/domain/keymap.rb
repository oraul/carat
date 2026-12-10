require_relative "key_notation"
require_relative "mode"
require_relative "keymap_node"
require_relative "keymap_match"
require_relative "config"
require_relative "rc_parser"
require_relative "rc_line"

module Carat
  module Domain
    # One trie per mode from key sequences to action names or remap
    # sequences, built only from keymap lines: a plugin's defaults, then
    # the configuration's. Every binding
    # records its owner: the plugin whose defaults added it, or "" for the
    # configuration, so a plugin's bindings can be removed with it and a
    # second plugin cannot take another's keys. A Struct record: the roots
    # fill as bindings are added, errors collect as they are found, and
    # conflicts between plugins collect as "mode.keys is already bound by
    # plugin name". The names keymap.group lines give normal-mode prefixes
    # are kept apart from the tries, keyed by the prefix's codes, so a
    # group line never changes what a key looks up. Each name records the
    # owner that gave it, so remove_owner drops a plugin's names with it.
    class Keymap < Struct.new(:roots, :errors, :conflicts, :groups, :group_owners, keyword_init: true)
      # @rbs @roots: Hash[String, KeymapNode]
      # @rbs @errors: Array[String]
      # @rbs @conflicts: Array[String]
      # @rbs @groups: Hash[String, String]
      # @rbs @group_owners: Hash[String, String]

      # The empty literals are stored through the writers, not passed to
      # super: an empty array literal is typed Array[Integer] by default, and
      # only an assignment coerces it to the pinned member type.
      #: () -> void
      def initialize
        super()
        self.roots = {}
        self.errors = []
        self.conflicts = []
        self.groups = {}
        self.group_owners = {}
      end

      # Whether a keymap value names an action: one or more namespace
      # segments and the action, in lowercase letters, digits, and
      # underscores joined by dots, as plugin.hello.greet; anything else is
      # a key sequence to replay. The check reads bytes, so a value that
      # is not UTF-8 is not an action name instead of raising, as a pattern
      # would.
      #: (String) -> bool
      def self.action_name?(value)
        RcParser.key?(value, 0, value.bytesize)
      end

      # The keymap lines, keymap.pick <keys> <action>, that bind in normal
      # mode of a pick list's buffer, as the definition pick list's, and in
      # no editor mode.
      PICK = "pick"

      # The keymap lines, keymap.reading <keys> <action>, that bind in
      # normal mode of a reading view's buffer, and in no editor mode.
      READING = "reading"

      # The keymap lines, keymap.logs <keys> <action>, that bind in normal
      # mode of a container's log buffer (a tab or a split), and in no
      # editor mode.
      LOGS = "logs"

      # The most keys one binding may hold: the trie is one node deep per
      # key, and removing a plugin's bindings walks it recursively, so a
      # hostile binding of a million keys would overflow the stack.
      MAX_KEYS = 64

      # Binds the configuration's lines of a scope, PICK, READING, or LOGS, in
      # normal mode, in order, so a later line wins and "none" removes a
      # binding, with <leader> from the configuration: the keymap of a pick
      # list's buffer, a reading view's, or a log's, which no editor mode shares.
      # A line that does not bind is skipped, and so is one whose action
      # name known does not hold, as add_checked refuses it and notes it.
      #: (Config, String, Hash[String, bool]) -> void
      def add_scoped(config, scope, known)
        leader = config.leader
        i = 0
        n = config.count
        while i < n
          line = config.line_at(i)
          words = line.words
          if line.scope == "keymap" && line.name == scope && words.length == 2
            value = words[1].to_s
            refused = Keymap.action_name?(value) && !known.key?(value)
            bind_text(Mode::NORMAL, words[0].to_s, value, leader, "", config.shipped?(line)) unless refused
          end
          i += 1
        end
      end

      # Builds a keymap from keymap lines, as a plugin gives them for its
      # scratch buffer, expanding <leader> with the given leader. Lines
      # that do not bind are recorded in errors as "line: reason".
      #: (untyped, String) -> Keymap
      def self.from_lines(lines, leader)
        keymap = Keymap.new
        keymap.add_lines(lines, leader, "")
        keymap
      end

      # Adds keymap lines, "keymap.<mode> <keys> <action>", with their
      # owner, over the bindings already present, which is how a plugin's
      # defaults go in before the configuration. A line that does not bind
      # is recorded in errors as "line: reason"; a plugin's binding of
      # keys another plugin holds is not added and is recorded in
      # conflicts. Anything but a list of strings adds nothing.
      #: (untyped, String, String) -> void
      def add_lines(lines, leader, owner)
        return unless lines.is_a?(Array)
        none = Keymap.no_actions
        lines.each do |item|
          text = item.to_s
          parsed = RcParser.parse(text)
          if !parsed.ok?
            errors << "#{text}: #{parsed.error}"
          elsif !parsed.blank?
            line = RcLine.from_parse("", 0, 0, parsed)
            problem = line.scope == "keymap" ? apply(line, leader, owner, none, false, true) : "not a keymap line"
            errors << "#{text}: #{problem}" unless problem.empty?
          end
        end
      end

      # Adds the configuration's keymap lines in order, so a later line
      # wins and "none" removes a binding, with <leader> from the
      # configuration. A line naming an unknown mode, without exactly keys
      # and an action, with keys that do not parse, or binding an action
      # name known does not hold is noted on the configuration as
      # "file:line: message" and skipped; the other lines still go in.
      #: (Config, Hash[String, bool]) -> void
      def add_checked(config, known)
        leader = config.leader
        i = 0
        n = config.count
        while i < n
          line = config.line_at(i)
          if line.scope == "keymap"
            problem = apply(line, leader, "", known, true, config.shipped?(line))
            config.note(line, problem) unless problem.empty?
          end
          i += 1
        end
      end

      # An empty action table typed as the known actions are.
      #: () -> Hash[String, bool]
      def self.no_actions
        table = { "" => true }
        table.clear
        table
      end

      #: (Symbol, Array[Integer], String?, String, bool) -> void
      def bind_owned(mode, codes, value, owner, builtin)
        if value.nil?
          unbind(mode, codes)
          return
        end
        node = root(mode)
        i = 0
        while i < codes.length
          node = node.child_for(codes[i])
          node.builtin = true if builtin
          i += 1
        end
        node.value = value
        node.owner = owner
      end

      # Removes every binding the owner added, in every mode, and the
      # nodes left with neither a value nor children, and the group names
      # the owner gave.
      #: (String) -> void
      def remove_owner(owner)
        return if owner.empty?
        tops = roots.values
        i = 0
        while i < tops.length
          clear_owner(tops[i], owner)
          i += 1
        end
        drop_groups(owner)
      end

      # The node the keys lead to in the mode's trie, an empty node when
      # they lead nowhere, so the answer is never nil.
      #: (Symbol, Array[Integer]) -> KeymapNode
      def node_at(mode, codes)
        node = find_node(mode, codes)
        return KeymapNode.new if node.nil?
        node
      end

      # The name a keymap.group line gave the prefix the keys spell, "" for
      # none or a mode other than normal.
      #: (Symbol, Array[Integer]) -> String
      def group_of(mode, codes)
        return "" unless mode == Mode::NORMAL
        name = groups[group_key(codes)]
        name.nil? ? "" : name
      end

      #: (Symbol, Array[Integer]) -> KeymapMatch
      def lookup(mode, codes)
        node = find_node(mode, codes)
        return KeymapMatch.new(kind: :none, value: nil, builtin: false) if node.nil?
        value = node.value
        builtin = node.builtin
        if value.nil?
          return KeymapMatch.new(kind: :none, value: nil, builtin: false) if node.leaf?
          KeymapMatch.new(kind: :prefix, value: nil, builtin: builtin)
        elsif node.leaf?
          KeymapMatch.new(kind: :match, value: value, builtin: builtin)
        else
          KeymapMatch.new(kind: :match_prefix, value: value, builtin: builtin)
        end
      end

      private

      # Applies one keymap line for the owner and returns its problem, ""
      # when it bound or was a good leader line. Only the configuration
      # (owner "") may set the leader, a keymap.pick line, or a
      # keymap.reading line; with check, an action name known
      # does not hold is refused. builtin says the line is not the
      # user's or a project's: a shipped default or a plugin's, whose
      # prefixes wait without a time limit.
      #: (RcLine, String, String, Hash[String, bool], bool, bool) -> String
      def apply(line, leader, owner, known, check, builtin)
        name = line.name
        words = line.words
        if name == Config::LEADER
          return "a plugin cannot set keymap.leader" unless owner.empty?
          return Config.leader_problem(words)
        end
        return name_group(line, leader, owner) if name == Config::GROUP
        scoped = name == PICK || name == READING || name == LOGS
        return "a plugin cannot set keymap.#{name}" if scoped && !owner.empty?
        mode = scoped ? Mode::NORMAL : Mode.from_name(name)
        return "unknown mode #{name}" if mode.nil?
        return "#{line.key} takes keys and an action" unless words.length == 2
        value = words[1].to_s
        return "unknown action #{value}" if check && Keymap.action_name?(value) && !known.key?(value)
        # A pick, reading, or logs line is checked here and bound only by
        # add_scoped, never in an editor mode.
        return scoped_problem(words[0].to_s, value, leader) if scoped
        bind_text(mode, words[0].to_s, value, leader, owner, builtin)
      end

      # Binds keys in notation to an action name or a key sequence, or
      # unbinds them for "none", for the owner, and returns the problem, ""
      # when there is none: keys longer than MAX_KEYS, a key sequence that
      # does not parse (it is stored with <leader> expanded), and a
      # completion binding of more than one key, which HandleKey would
      # never look up (it asks the layer for a single key), are problems. A
      # plugin's binding of keys another plugin holds is recorded in
      # conflicts instead. builtin marks the nodes the keys pass through as
      # ones a shipped default or a plugin uses (KeymapNode#builtin).
      #: (Symbol, String, String, String, String, bool) -> String
      def bind_text(mode, keys, value, leader, owner, builtin)
        parsed = parse_keys(keys, leader)
        return parsed.error.to_s unless parsed.ok?
        return "a completion binding takes one key" if mode == Mode::COMPLETION && parsed.codes.length > 1
        return "empty action" if value.empty?
        sequence = sequence_of(value, leader)
        return sequence.error.to_s unless sequence.ok?
        text = sequence.codes.empty? ? value : spelled(sequence.codes)
        holder = holder_of(mode, parsed.codes)
        if !owner.empty? && !holder.empty? && holder != owner
          conflicts << "#{Mode.name_of(mode)}.#{keys} is already bound by plugin #{holder}"
          return ""
        end
        bind_owned(mode, parsed.codes, value == Config::NONE ? nil : text, owner, builtin)
        ""
      end

      # The problem a keymap.pick, keymap.reading, or keymap.logs line has, "" when none:
      # its keys and its value are checked as bind_text checks them, and
      # nothing is bound, since add_scoped binds the line.
      #: (String, String, String) -> String
      def scoped_problem(keys, value, leader)
        parsed = parse_keys(keys, leader)
        return parsed.error.to_s unless parsed.ok?
        return "empty action" if value.empty?
        sequence_of(value, leader).error.to_s
      end

      # The codes of keys in notation, or the problem of the keys: one that
      # does not parse, no key at all, or more than MAX_KEYS.
      #: (String, String) -> KeyNotation::Result
      def parse_keys(keys, leader)
        parsed = KeyNotation.parse(keys, leader)
        return parsed unless parsed.ok?
        return KeyNotation::Result.new(codes: [], error: "empty key") if parsed.codes.empty?
        return KeyNotation::Result.new(codes: [], error: "more than #{MAX_KEYS} keys") if parsed.codes.length > MAX_KEYS
        parsed
      end

      # The parse of a value that is a key sequence, <leader> expanded. An
      # action name and none are no sequence: they parse to no codes and no
      # error.
      #: (String, String) -> KeyNotation::Result
      def sequence_of(value, leader)
        return KeyNotation::Result.new(codes: [], error: nil) if value == Config::NONE || Keymap.action_name?(value)
        KeyNotation.parse(value, leader)
      end

      # The plugin that owns the binding of the keys, "" when the keys are
      # unbound or the configuration bound them.
      #: (Symbol, Array[Integer]) -> String
      def holder_of(mode, codes)
        node = find_node(mode, codes)
        return "" if node.nil?
        node.value.nil? ? "" : node.owner
      end

      # The node the keys lead to in the mode's trie, nil when they lead
      # nowhere, a mode nothing is bound in included: it makes no root. The
      # one walk from a root along keys; node_at, lookup, and holder_of
      # read the trie through it, and unbind keeps the nodes it passes.
      #: (Symbol, Array[Integer]) -> KeymapNode?
      def find_node(mode, codes)
        return nil unless roots.key?(Mode.name_of(mode))
        node = root(mode)
        i = 0
        while i < codes.length
          return nil unless node.child?(codes[i])
          node = node.child_for(codes[i])
          i += 1
        end
        node
      end

      # Names the normal-mode prefix of a keymap.group line, leaving the
      # tries as they are, and returns the problem, "" when there is none.
      # The owner is kept with the name, for remove_owner.
      #: (RcLine, String, String) -> String
      def name_group(line, leader, owner)
        words = line.words
        return "#{line.key} takes keys and a name" unless words.length == 2
        parsed = parse_keys(words[0].to_s, leader)
        return parsed.error.to_s unless parsed.ok?
        key = group_key(parsed.codes)
        groups[key] = words[1].to_s
        group_owners[key] = owner
        ""
      end

      # Drops the group names the owner gave.
      #: (String) -> void
      def drop_groups(owner)
        keys = group_owners.keys
        i = 0
        while i < keys.length
          if group_owners[keys[i]] == owner
            groups.delete(keys[i])
            group_owners.delete(keys[i])
          end
          i += 1
        end
      end

      # The notation of the codes, one key after another, so a key sequence
      # is stored with <leader> expanded.
      #: (Array[Integer]) -> String
      def spelled(codes)
        text = +""
        i = 0
        while i < codes.length
          text << KeyNotation.format(codes[i])
          i += 1
        end
        text
      end

      # The key of a prefix in groups: its codes in decimal, joined by
      # spaces.
      #: (Array[Integer]) -> String
      def group_key(codes)
        text = +""
        i = 0
        while i < codes.length
          text << " " if i > 0
          text << codes[i].to_s
          i += 1
        end
        text
      end

      # Removes the binding of the keys (a none line) and the nodes left
      # with neither a value nor children, deepest first, as clear_owner
      # does, so a shorter binding is no prefix of nothing. The descent
      # keeps the nodes it visits in a trail, which the pruning reads, so
      # the trie is walked once. Keys that were never bound create no node;
      # longer bindings under the keys stay.
      #: (Symbol, Array[Integer]) -> void
      def unbind(mode, codes)
        return unless roots.key?(Mode.name_of(mode))
        trail = [root(mode)]
        i = 0
        while i < codes.length
          return unless trail[i].child?(codes[i])
          trail << trail[i].child_for(codes[i])
          i += 1
        end
        bound = trail[codes.length]
        bound.value = nil
        bound.owner = ""
        depth = codes.length
        while depth > 0
          return unless trail[depth].value.nil? && trail[depth].leaf?
          trail[depth - 1].children.delete(KeymapNode.key_of(codes[depth - 1]))
          depth -= 1
        end
      end

      #: (KeymapNode, String) -> void
      def clear_owner(node, owner)
        if node.owner == owner
          node.value = nil
          node.owner = ""
        end
        keys = node.children.keys
        i = 0
        while i < keys.length
          child = node.child_named(keys[i])
          clear_owner(child, owner)
          node.children.delete(keys[i]) if child.value.nil? && child.leaf?
          i += 1
        end
      end

      #: (Symbol) -> KeymapNode
      def root(mode)
        name = Mode.name_of(mode)
        existing = roots[name]
        return existing unless existing.nil?
        node = KeymapNode.new
        roots[name] = node
        node
      end
    end
  end
end
