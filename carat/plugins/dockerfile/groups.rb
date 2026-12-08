module Carat
  module Plugins
    module Dockerfile
      # The highlight groups the Dockerfile tokenizer uses, by its own
      # index; NAMES are the editor's group names, which the plugin
      # resolves to ids through the host once, when it is activated.
      module Groups
        COMMENT = 0
        KEYWORD = 1
        STRING = 2
        IDENTIFIER = 3
        SPECIAL_CHAR = 4
        DELIMITER = 5

        NAMES = ["Comment", "Keyword", "String", "Identifier", "SpecialChar", "Delimiter"]
      end
    end
  end
end
