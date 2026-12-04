require_relative "../../plugin_api"
require_relative "status_entry"
require_relative "status_list"

module Carat
  module Plugins
    module Git
      # Reads the text of `git status --porcelain -z --untracked-files=all`
      # into a StatusList. A record is two letters, a space, and a path, up
      # to a NUL; a rename or a copy (R or C in either letter) is followed
      # by a second record, its original path, which belongs to the entry
      # and is no entry of its own. An untracked file's "??" is read as
      # "?" unstaged, an ignored one and a record that has no letters, no
      # space after them, or no path are skipped. The host cuts a task's
      # text at 64 KiB, so a text of TEXT_LIMIT bytes or more is read as
      # cut: the list drops its last record, which may be partial, and is
      # marked truncated. The text is git's output, untrusted.
      module StatusReader
        TEXT_LIMIT = 65_532
        LETTERS = "MADRCTU? !"

        # The entries of the status text.
        #: (String) -> StatusList
        def self.read(text)
          list = StatusList.new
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
            if staged == "?" && unstaged == "?"
              staged = " "
            end
            list.add(StatusEntry.new(staged: staged == " " ? "" : staged, unstaged: unstaged == " " ? "" : unstaged, path: field.byteslice(3, field.bytesize - 3).to_s, original: original))
          end
          list.cut if text.bytesize >= TEXT_LIMIT
          list
        end

        # Whether the field is two status letters, a space, and a path.
        #: (String) -> bool
        def self.record?(field)
          return false if field.bytesize < 4
          return false unless field.getbyte(2).to_i == 32
          letter?(field.getbyte(0).to_i) && letter?(field.getbyte(1).to_i)
        end

        # Whether the byte is a letter git writes in a status column.
        #: (Integer) -> bool
        def self.letter?(byte)
          LETTERS.include?(byte.chr)
        end
      end
    end
  end
end
