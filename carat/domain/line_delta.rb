require_relative "utf8"

module Carat
  module Domain
    # What changed between the lines a language server was sent and the
    # lines now, as the one ranged content change of an incremental
    # didChange: the span between the common leading and trailing lines,
    # narrowed within its first and last lines to the bytes that differ
    # (on character boundaries, never overlapping), in zero-based lines
    # and UTF-16 characters. A span of whole lines starts and ends at
    # character 0; the end may be the line after the last, which the
    # text's final line ending makes valid.
    module LineDelta
      # The content change that turns sent into lines, whose lines are
      # joined by ending: a hash of a "range" and the "text" replacing it.
      #: (Array[String], Array[String], String) -> Hash[String, untyped] # a JSON object's values are of several types
      def self.change(sent, lines, ending)
        limit = [sent.length, lines.length].min
        top = 0
        top += 1 while top < limit && sent[top] == lines[top]
        bottom = 0
        bottom += 1 while bottom < limit - top && sent[sent.length - 1 - bottom] == lines[lines.length - 1 - bottom]
        sent_end = sent.length - bottom
        lines_end = lines.length - bottom
        text = lines[top...lines_end].to_a.join(ending)
        if sent_end == top || lines_end == top
          text += ending if lines_end > top
          return replacing(top, 0, sent_end, 0, text)
        end
        first = sent[top].to_s
        last = sent[sent_end - 1].to_s
        head = shared_head(first, lines[top].to_s)
        tail = shared_tail(last, lines[lines_end - 1].to_s)
        tail = [tail, first.bytesize - head].min if sent_end - top == 1
        tail = [tail, lines[top].to_s.bytesize - head].min if lines_end - top == 1
        tail -= 1 while tail > 0 && Utf8.continuation?(last, last.bytesize - tail)
        replacing(top, Utf8.utf16_length(first.byteslice(0, head).to_s), sent_end - 1, Utf8.utf16_length(last.byteslice(0, last.bytesize - tail).to_s), text.byteslice(head, text.bytesize - head - tail).to_s)
      end

      # The bytes two lines share at their start, backed off to a
      # character boundary.
      #: (String, String) -> Integer
      def self.shared_head(left, right)
        limit = [left.bytesize, right.bytesize].min
        count = 0
        count += 1 while count < limit && left.getbyte(count) == right.getbyte(count)
        count -= 1 while count > 0 && (Utf8.continuation?(left, count) || Utf8.continuation?(right, count))
        count
      end

      # The bytes two lines share at their end.
      #: (String, String) -> Integer
      def self.shared_tail(left, right)
        limit = [left.bytesize, right.bytesize].min
        count = 0
        count += 1 while count < limit && left.getbyte(left.bytesize - 1 - count) == right.getbyte(right.bytesize - 1 - count)
        count
      end

      # A content change replacing the range between two positions.
      #: (Integer, Integer, Integer, Integer, String) -> Hash[String, untyped] # a JSON object's values are of several types
      def self.replacing(start_line, start_character, end_line, end_character, text)
        { "range" => { "start" => { "line" => start_line, "character" => start_character }, "end" => { "line" => end_line, "character" => end_character } }, "text" => text }
      end
    end
  end
end
