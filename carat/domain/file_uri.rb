require_relative "root_word"

module Carat
  module Domain
    # The file URIs a language server names documents by, read and made
    # without touching the disk. A URI is read as a path by its bytes:
    # every percent escape is decoded to its byte and the whole path is
    # accepted only when it is valid UTF-8, so an overlong form, a
    # surrogate, and a truncated sequence are refused as one. A path is
    # written with every byte but the unreserved ones and the slashes
    # escaped.
    module FileUri
      SCHEME = "file:"
      # The longest path read, in bytes.
      PATH_LIMIT = 4096

      # The absolute path of a file URI, percent escapes decoded; "" for
      # another scheme, a malformed escape, bytes that are not UTF-8, a
      # raw byte that is not ASCII, a path not absolute, one holding a
      # control character (a raw byte or a decoded escape below 0x20 or
      # DEL, NUL among them) or a . or .. segment (RootWord's rule, so no
      # path reads as inside the project while it leaves it), or one over
      # PATH_LIMIT bytes.
      #: (String) -> String
      def self.path_of(uri)
        prefix = "#{SCHEME}//"
        n = uri.bytesize
        return "" unless uri.start_with?(prefix) && n <= PATH_LIMIT * 3
        out = +""
        i = prefix.bytesize
        while i < n
          b = uri.getbyte(i).to_i
          return "" if b < 0x20 || b == 0x7F || b >= 0x80
          if b == 37
            value = escaped(uri, i)
            return "" if value < 0x20 || value == 0x7F
            out << value.chr
            i += 3
          else
            out << b.chr
            i += 1
          end
        end
        out.force_encoding(Encoding::UTF_8)
        return "" unless out.valid_encoding? && out.start_with?("/") && out.bytesize <= PATH_LIMIT && RootWord.root?(out)
        out
      end

      # The file URI of an absolute path: the scheme, two slashes, and the
      # path with every byte but the unreserved ones and slashes escaped
      # in upper case hexadecimal.
      #: (String) -> String
      def self.uri_of(path)
        out = +SCHEME
        out << "//"
        i = 0
        while i < path.bytesize
          b = path.getbyte(i).to_i
          if unreserved?(b)
            out << b.chr
          else
            out << format("%%%02X", b)
          end
          i += 1
        end
        out
      end

      # The byte a percent escape at i stands for, -1 when there is none.
      #: (String, Integer) -> Integer
      def self.escaped(uri, i)
        return -1 if i + 2 >= uri.bytesize
        high = hex_value(uri.getbyte(i + 1).to_i)
        low = hex_value(uri.getbyte(i + 2).to_i)
        return -1 if high < 0 || low < 0
        high * 16 + low
      end

      # The value of a hexadecimal digit's byte, -1 for another byte.
      #: (Integer) -> Integer
      def self.hex_value(b)
        return b - 48 if b >= 48 && b <= 57
        return b - 55 if b >= 65 && b <= 70
        return b - 87 if b >= 97 && b <= 102
        -1
      end

      #: (Integer) -> bool
      def self.unreserved?(b)
        (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 45 || b == 46 || b == 95 || b == 126 || b == 47
      end
    end
  end
end
