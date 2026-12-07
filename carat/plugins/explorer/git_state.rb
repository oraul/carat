require_relative "../../plugin_api"

module Carat
  module Plugins
    module Explorer
      # The git state the tree shows: the letter of each changed file and
      # the folders that hold a change, read from the text of `git status
      # --porcelain -z --untracked-files=all`. A record is two letters, a
      # space, and a path up to a NUL; a rename or a copy is followed by its
      # original path, which belongs to the entry; an ignored entry and a
      # record with no letters, space, or path are skipped; a text of
      # TEXT_LIMIT bytes or more is read as cut by the host and drops its
      # last record, which may be partial. A plugin may require only the
      # plugin API and files of its own directory, so this is the
      # explorer's copy of the git plugin's StatusReader, which a test holds
      # to the same entries. The text is git's, untrusted: no part of it is
      # ever drawn. A row shows one of a fixed set of letters or the dot,
      # chosen here, and a path that holds a control or an invisible format
      # character shows the marker MARKER in place of its letter, its name
      # in the row with each such character shown as "?".
      class GitState
        TEXT_LIMIT = 65_532
        LETTERS = "MADRCTU? !"
        MARKER = "!"
        MIN_WIDTH = 6

        # @rbs @letters: Hash[String, String]
        # @rbs @dots: Hash[String, String]

        #: () -> void
        def initialize
          @letters = {}
          @dots = {}
        end

        # Forgets every file.
        #: () -> void
        def clear
          @letters = {}
          @dots = {}
        end

        # Reads the status of the repository at root, a normalized absolute
        # path, replacing what was held. A path git gave that is absolute
        # or climbs out of the repository is skipped.
        #: (String, String) -> void
        def load(root, text)
          clear
          entries = GitState.parse(text)
          i = 0
          while i < entries.length
            entry = entries[i]
            path = entry[2].to_s
            i += 1
            next if path.start_with?("/") || path.split("/").include?("..")
            full = PluginApi::Paths.normalize(PluginApi::Paths.join(root, path))
            letter = GitState.odd?(path) ? MARKER : GitState.letter_of(entry[0].to_s, entry[1].to_s)
            @letters[full] = letter
            dir = PluginApi::Paths.dirname(full)
            while PluginApi::Paths.inside?(root, dir)
              @dots[dir] = ""
              dir = PluginApi::Paths.dirname(dir)
            end
          end
        end

        # The letter of a changed file, "" for any other path.
        #: (String) -> String
        def letter(path)
          found = @letters[path]
          found.nil? ? "" : found
        end

        # Whether a folder holds a changed file, at any depth.
        #: (String) -> bool
        def dot?(path)
          @dots.key?(path)
        end

        # The mark of a tree entry: a file's letter, a folder's dot (the
        # glyph given) when it holds a change, "" for none.
        #: (String, bool, String) -> String
        def mark(path, directory, dot)
          return dot?(path) ? dot : "" if directory
          letter(path)
        end

        # The entries of the status text as [staged, unstaged, path,
        # original], a blank column as "", an untracked file "?" unstaged.
        #: (String) -> Array[Array[String]]
        def self.parse(text)
          out = [[""]]
          out.clear
          fields = text.split("\0")
          i = 0
          while i < fields.length
            field = fields[i]
            i += 1
            next unless record?(field)
            staged = field.byteslice(0, 1).to_s
            unstaged = field.byteslice(1, 1).to_s
            next if staged == "!" && unstaged == "!"
            original = ""
            if staged == "R" || staged == "C" || unstaged == "R" || unstaged == "C"
              original = fields[i].to_s if i < fields.length
              i += 1
            end
            staged = " " if staged == "?" && unstaged == "?"
            out << [staged == " " ? "" : staged, unstaged == " " ? "" : unstaged, field.byteslice(3, field.bytesize - 3).to_s, original]
          end
          out.pop if text.bytesize >= TEXT_LIMIT && !out.empty?
          out
        end

        # Whether the field is two status letters, a space, and a path.
        #: (String) -> bool
        def self.record?(field)
          return false if field.bytesize < 4
          return false unless field.getbyte(2).to_i == 32
          LETTERS.include?(field.getbyte(0).to_i.chr) && LETTERS.include?(field.getbyte(1).to_i.chr)
        end

        # The one letter a tree row shows for the two columns: M for a
        # conflict (both columns U, A, or D, or either one U), then D for a
        # deletion in either, A for an add, ? for an untracked file, M for
        # any other change (a rename, a copy included).
        #: (String, String) -> String
        def self.letter_of(staged, unstaged)
          return "M" if conflict?(staged, unstaged)
          return "D" if staged == "D" || unstaged == "D"
          return "A" if staged == "A"
          return "?" if unstaged == "?"
          "M"
        end

        # Whether the two columns are an unmerged pair: UU, AA, DD, AU, UA,
        # DU, or UD.
        #: (String, String) -> bool
        def self.conflict?(staged, unstaged)
          return true if staged == "U" || unstaged == "U"
          (staged == "A" || staged == "D") && staged == unstaged
        end

        # Whether a path holds a control character or an invisible format
        # or separator character (a bidirectional control, a zero-width
        # character, the line or paragraph separator, the soft hyphen, the
        # word joiner and invisible operators, an annotation mark, a tag).
        #: (String) -> bool
        def self.odd?(path)
          path.each_char do |char|
            return true if odd_code?(char.ord)
          end
          false
        end

        # The text with each such character shown as "?", so a marked row
        # takes one cell for each character it holds and cannot send a
        # control sequence or reorder itself.
        #: (String) -> String
        def self.shown(text)
          return text unless odd?(text)
          out = +""
          text.each_char do |char|
            out << (odd_code?(char.ord) ? "?" : char)
          end
          out
        end

        # Whether the code point is a control or an invisible format or
        # separator character: the ranges SafeText.format_control? holds.
        #: (Integer) -> bool
        def self.odd_code?(code)
          return true if code < 0x20 || (code >= 0x7F && code < 0xA0) || code == 0x00AD || code == 0x061C || code == 0xFEFF
          return true if code == 0x06DD || code == 0x070F || code == 0x08E2 || code == 0x180E || (code >= 0x0600 && code <= 0x0605)
          return true if (code >= 0x200B && code <= 0x200F) || (code >= 0x2028 && code <= 0x202E) || (code >= 0x2060 && code <= 0x206F)
          return true if (code >= 0xFFF9 && code <= 0xFFFB) || (code >= 0x1D173 && code <= 0x1D17A)
          code >= 0xE0000 && code <= 0xE007F
        end

        # The line with the mark in the last cell of a row of width cells,
        # a space between: padded, or cut with an ellipsis to make room. A
        # line too long for its row is cut with or without a mark. A width
        # too narrow to hold a mark beside some text leaves the line as it
        # is.
        #: (String, String, Integer) -> String
        def self.place(line, mark, width)
          return line if width < MIN_WIDTH
          room = mark.empty? ? width : width - 2
          text = line
          text = text[0, kept(text, room)].to_s + "…" if text.length > room
          return text if mark.empty?
          text + " " * (room - text.length) + " " + mark
        end

        # The column of the ellipsis place puts in a line cut to its row,
        # -1 for a line it leaves whole.
        #: (String, String, Integer) -> Integer
        def self.cut_column(line, mark, width)
          return -1 if width < MIN_WIDTH
          room = mark.empty? ? width : width - 2
          line.length > room ? kept(line, room) : -1
        end

        # The characters of a line cut to room cells that stay before the
        # ellipsis: one cell less than the room, the spaces the cut leaves
        # at their end dropped, so the ellipsis follows the last character.
        #: (String, Integer) -> Integer
        def self.kept(text, room)
          n = room - 1
          n -= 1 while n > 0 && text[n - 1] == " "
          n
        end

        # The highlight group a mark is drawn in, the file-icon groups the
        # themes color cyan (M and the dot), green (A), dim (?, and the
        # marker), and red (D), "" for no mark.
        #: (String, String) -> String
        def self.group_name(mark, dot)
          return "" if mark.empty?
          return "DevIconSymlink" if mark == dot || mark == "M"
          return "DevIconSh" if mark == "A"
          return "DevIconRb" if mark == "D"
          "DevIconDefault"
        end
      end
    end
  end
end
