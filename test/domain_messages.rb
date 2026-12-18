require_relative "../carat/domain/editor_state"
require_relative "../carat/domain/json"
require_relative "../carat/domain/notices"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainMessagesTest
  D = Carat::Domain

  # A history after showing each text as EditorState#show does, an "E"
  # first meaning an error, read back as its text lines.
  #: (untyped) -> Array[String] # a table value is mixed
  def self.kept(texts)
    state = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: D::Buffer.from_text("", nil))), options: D::Options.new)
    list = texts.to_a
    i = 0
    while i < list.length
      text = Carat::Json.element(list, i).to_s
      state.show(text, text.start_with?("E"))
      i += 1
    end
    history = state.message_history
    out = []
    i = 0
    while i < history.count
      out << history.text_at(i)
      i += 1
    end
    out
  end

  # Notices added at time 0 with the levels given, then expired at each
  # time; answers the texts left after each.
  #: (untyped, untyped) -> Array[String] # a table value is mixed
  def self.left(levels, times)
    notices = D::Notices.new(message_history: D::MessageHistory.new)
    list = levels.to_a
    i = 0
    while i < list.length
      notices.add("n#{i}", Carat::Json.element(list, i).to_i, 0.0)
      i += 1
    end
    out = []
    steps = times.to_a
    i = 0
    while i < steps.length
      notices.expire(Carat::Json.element(steps, i).to_s.to_f)
      out << texts_of(notices)
      i += 1
    end
    out
  end

  #: (Carat::Domain::Notices) -> String
  def self.texts_of(notices)
    words = []
    i = 0
    while i < notices.count
      words << notices.text_at(i)
      i += 1
    end
    words.join(",")
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_messages")

    # Rows are [label, texts shown, history kept].
    t.table([
      ["one-line texts in order", ["saved", "E37: No write"], ["saved", "E37: No write"]],
      ["an empty text is not kept", ["", "x"], ["x"]],
      ["a listing is not kept", ["a\nb", "y"], ["y"]],
      ["an error of two lines is kept whole", ["E37: No write\nE162: buffer", "y"], ["E37: No write\nE162: buffer", "y"]],
      ["nothing shown, nothing kept", [], []]
    ]) do |texts|
      kept(texts)
    end

    # Scenario: The oldest entry is dropped.
    history = D::MessageHistory.new
    i = 0
    while i < 501
      history.add("m#{i}")
      i += 1
    end
    t.assert_equal([500, "m1", "m500"], [history.count, history.text_at(0), history.text_at(499)], "past 500 the oldest is dropped")
    history.clear
    t.assert_equal([0, ""], [history.count, history.to_s], "clear empties the history")

    state = D::EditorState.new(message_history: D::MessageHistory.new, tabs: D::TabList.new(window: D::Window.new(buffer: D::Buffer.from_text("", nil))), options: D::Options.new)
    state.show("E492: Not an editor command: foo", true)
    state.show_output("listing")
    state.show("info", false)
    t.assert_equal(["E492: Not an editor command: foo\ninfo", "info"], [state.message_history.to_s, state.message], "show keeps a message, show_output does not")

    # Rows are [label, [levels added at 0, times expired at], texts left].
    t.cases([
      ["info leaves at 3, warning at 5, error at 8", [[0, 1, 2], ["2.9", "3.0", "5.0", "7.9", "8.0"]], ["n0,n1,n2", "n1,n2", "n2", "n2", ""]],
      ["a fourth replaces the oldest", [[2, 2, 2, 2], ["0.0"]], ["n1,n2,n3"]],
      ["a level out of range is info", [[7], ["2.9", "3.0"]], ["n0", ""]]
    ]) do |input|
      left(input[0], input[1])
    end

    notices = D::Notices.new(message_history: D::MessageHistory.new)
    t.assert_equal(8.0, notices.wait(1.0), "with none shown the wait is the longest lifetime")
    notices.add("w", D::MessageHistory::WARNING, 1.0)
    notices.add("i", D::MessageHistory::INFO, 2.0)
    notices.add("a\nb", D::MessageHistory::INFO, 2.0)
    t.assert_equal([4.0, 0.0, "w\ni", [1, 2]], [notices.wait(1.0), notices.wait(9.0), notices.message_history.to_s, [notices.serial_at(0), notices.serial_at(1)]], "the wait to the next deadline, each notice kept in the history with a serial")
    t.assert_equal([true, false], [notices.expire(5.0), notices.expire(5.0)], "expire answers whether one went")

    t.finish
  end
end

DomainMessagesTest.main if __FILE__ == $0
