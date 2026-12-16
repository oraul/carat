require_relative "../carat/domain/container"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# A container is a value of four strings the tool answered, kept as they
# came, and an id is 12 to 64 hexadecimal digits, the one rule every
# operation checks before it builds an argument list.
module DomainContainerTest
  # A typed helper: a table value is untyped, and an untyped argument
  # widens the library method it reaches for every test (docs/spinel-notes.md).
  #: (untyped) -> bool # a table value is mixed
  def self.id_ok(text)
    Carat::Domain::Container.id?(text.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_container")

    # Scenario "A container id is 12 to 64 hexadecimal digits".
    t.table([
      ["twelve digits is an id", "0123456789ab", true],
      ["sixty-four digits is an id", "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef", true],
      ["capital hexadecimal digits are an id", "0123456789AB", true],
      ["eleven digits is not an id", "0123456789a", false],
      ["sixty-five digits is not an id", "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0", false],
      ["a g is not a hexadecimal digit", "0123456789ag", false],
      ["a space is not a digit", "0123456789 b", false],
      ["a dash is not a digit, so no option passes for an id", "--all0123456789", false],
      ["a line break after an id is not an id", "0123456789ab\n", false],
      ["an empty text is not an id", "", false]
    ]) do |text|
      id_ok(text)
    end

    box = Carat::Domain::Container.new(id: "0123456789ab", name: "web", image: "nginx:1", state: "running")
    t.assert_equal(["0123456789ab", "web", "nginx:1", "running"], [box.id, box.name, box.image, box.state], "a container holds its id, name, image, and state")

    raw = "a\e[31m‮b\xFF"
    kept = Carat::Domain::Container.new(id: "0123456789ab", name: raw, image: raw, state: raw)
    t.assert_equal([raw, raw, raw], [kept.name, kept.image, kept.state], "a name, image, and state hold the bytes as they came")

    t.finish
  end
end

DomainContainerTest.main if __FILE__ == $0
