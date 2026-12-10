require_relative "../../domain/control_text"
require_relative "../../domain/display_width"
require_relative "../../domain/utf8"

module Carat
  module UseCases
    # Text a container's tool answered made safe to show, the one cleaner of
    # the container requests: escape sequences and controls dropped
    # (ControlText.plain), a byte that is not UTF-8 U+FFFD, and each
    # invisible format character, U+202E among them, a space.
    module ContainerText
      # The text as safe text, at most bytes bytes of it read.
      #: (String, Integer) -> String
      def self.clean(text, bytes)
        plain = Domain::ControlText.plain(text, bytes)
        out = +""
        len = plain.bytesize
        i = 0
        while i < len
          b = plain.getbyte(i).to_i
          size = b < 0x80 ? 1 : Domain::Utf8.size_at(plain, i, len)
          code = size == 1 ? b : Domain::Utf8.code_at(plain, i, size)
          out << (Domain::DisplayWidth.format_char?(code) ? " " : plain.byteslice(i, size).to_s)
          i += size
        end
        out
      end
    end
  end
end
