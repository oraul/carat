require_relative "../../plugin_api"
require_relative "safe_text"

module Carat
  module Plugins
    module Git
      # Reads the answer of `git blame --porcelain -L N,N` for one line into
      # the rows of the blame float: the commit (its first eight characters),
      # the author, the date in the author's own zone, and the summary, each
      # after its label padded to 9 cells so the values share a column, the
      # author and the summary through SafeText since they are git's text,
      # a repository's to write. A line the working tree has not committed
      # yet, the commit of all zeros, is one row saying so, with no commit,
      # author, or date. An answer that is no blame (empty, or a first line
      # that is not an object name and three numbers) gives no rows.
      module BlameReader
        NOT_COMMITTED = "Not committed yet"
        COMMIT_SHOWN = 8
        # The cells of a label and the space after it, 7 for the longest
        # label (summary) plus 2, so the values start in one column.
        LABEL_CELLS = 9
        DAY = 86_400

        # The rows of the porcelain text, [] when it is no blame of a line.
        #: (String) -> Array[String]
        def self.rows(text)
          none = [""]
          none.clear
          lines = text.lines
          return none if lines.empty?
          sha = lines[0].to_s.split(" ")[0].to_s
          return none unless object_name?(sha)
          return [NOT_COMMITTED] if zeros?(sha)
          author = ""
          summary = ""
          time = 0
          zone = 0
          i = 1
          while i < lines.length
            line = lines[i].to_s.chomp
            break if line.start_with?("\t")
            if line.start_with?("author ")
              author = line.byteslice(7, line.bytesize - 7).to_s
            elsif line.start_with?("author-time ")
              time = line.byteslice(12, line.bytesize - 12).to_s.to_i
            elsif line.start_with?("author-tz ")
              zone = offset(line.byteslice(10, line.bytesize - 10).to_s)
            elsif line.start_with?("summary ")
              summary = line.byteslice(8, line.bytesize - 8).to_s
            end
            i += 1
          end
          [labelled("commit", sha[0, COMMIT_SHOWN].to_s), labelled("author", SafeText.of(author)), labelled("date", date(time + zone)), labelled("summary", SafeText.of(summary))]
        end

        # The label padded with spaces to LABEL_CELLS, then the value.
        #: (String, String) -> String
        def self.labelled(label, value)
          "#{label.ljust(LABEL_CELLS)}#{value}"
        end

        # Whether the text is a full object name: 40 or 64 hex digits.
        #: (String) -> bool
        def self.object_name?(text)
          return false unless text.length == 40 || text.length == 64
          text.each_char do |char|
            return false unless (char >= "0" && char <= "9") || (char >= "a" && char <= "f")
          end
          true
        end

        # Whether the text is made of zeros alone.
        #: (String) -> bool
        def self.zeros?(text)
          text.each_char do |char|
            return false unless char == "0"
          end
          true
        end

        # The seconds a zone of git's form, +HHMM or -HHMM, is from UTC, 0
        # for any other text.
        #: (String) -> Integer
        def self.offset(text)
          return 0 unless text.length == 5 && (text[0] == "+" || text[0] == "-")
          digits = text.byteslice(1, 4).to_s
          digits.each_char { |char| return 0 if char < "0" || char > "9" }
          seconds = digits.byteslice(0, 2).to_s.to_i * 3600 + digits.byteslice(2, 2).to_s.to_i * 60
          text[0] == "-" ? -seconds : seconds
        end

        # The calendar day of the seconds since 1970-01-01 as YYYY-MM-DD,
        # counted by floor division, which Ruby's integers do for a negative
        # number too, back to the civil date by the era arithmetic of the
        # proleptic Gregorian calendar.
        #: (Integer) -> String
        def self.date(seconds)
          z = seconds / DAY + 719_468
          era = z / 146_097
          day_of_era = z - era * 146_097
          year_of_era = (day_of_era - day_of_era / 1460 + day_of_era / 36_524 - day_of_era / 146_096) / 365
          year = year_of_era + era * 400
          day_of_year = day_of_era - (365 * year_of_era + year_of_era / 4 - year_of_era / 100)
          shifted = (5 * day_of_year + 2) / 153
          day = day_of_year - (153 * shifted + 2) / 5 + 1
          month = shifted < 10 ? shifted + 3 : shifted - 9
          year += 1 if month <= 2
          "#{year}-#{month < 10 ? "0" : ""}#{month}-#{day < 10 ? "0" : ""}#{day}"
        end
      end
    end
  end
end
