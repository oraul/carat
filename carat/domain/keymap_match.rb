module Carat
  module Domain
    # The result of looking up a key sequence: kind is :none (unbound and no
    # prefix), :prefix (more keys needed), :match (bound, nothing longer), or
    # :match_prefix (bound, and a longer binding exists). value is the bound
    # action name or remap sequence for :match and :match_prefix. builtin
    # says a shipped default or a plugin's binding passes through the node
    # the keys reach, so a :prefix waits without a time limit; a :prefix
    # of bindings the user's or a project's configuration made times out.
    # A Data value: equal by value and frozen.
    class KeymapMatch < Data.define(:kind, :value, :builtin)
      # @rbs @kind: Symbol
      # @rbs @value: String
      # @rbs @builtin: bool
    end
  end
end
