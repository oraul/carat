require_relative "../carat/domain/buffer"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainFiletypeTest
  D = Carat::Domain

  # A table row's values are untyped, and an untyped argument would widen
  # the detector's parameters for the whole program, so the path is
  # converted here; nil stays nil, for a buffer without a name.
  #: (untyped) -> String? # a table value is mixed
  def self.path_of(value)
    return nil if value.nil?
    value.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_filetype")

    # The table: extensions, whole names, then a shebang when the name says
    # nothing; "" for none.
    t.cases([
      ["an .rb file", ["lib/a.rb", ""], "ruby"],
      ["a .rake file", ["tasks/build.rake", ""], "ruby"],
      ["a .gemspec file", ["carat.gemspec", ""], "ruby"],
      ["a .ru file", ["app.ru", ""], "ruby"],
      ["Gemfile", ["Gemfile", ""], "ruby"],
      ["Rakefile in a directory", ["/src/Rakefile", ""], "ruby"],
      ["config.ru", ["config.ru", ""], "ruby"],
      ["an unknown extension", ["notes.txt", ""], ""],
      ["a dot file", [".rb", ""], ""],
      ["no extension", ["README", ""], ""],
      ["the extension is case sensitive", ["A.RB", ""], ""],
      ["a name that is not UTF-8", ["dir/caf\xE9.rb", ""], "ruby"],
      ["a ruby shebang", ["tool", "#!/usr/bin/ruby"], "ruby"],
      ["env ruby", ["tool", "#!/usr/bin/env ruby"], "ruby"],
      ["env with options", ["tool", "#!/usr/bin/env -S ruby -w"], "ruby"],
      ["env with a variable", ["tool", "#!/usr/bin/env RUBYOPT=-W ruby"], "ruby"],
      ["a versioned ruby", ["tool", "#! /opt/bin/ruby3.4"], "ruby"],
      ["another interpreter", ["tool", "#!/bin/sh"], ""],
      ["rubocop is not ruby", ["tool", "#!/usr/bin/env rubocop"], ""],
      ["a comment that is no shebang", ["tool", "# ruby"], ""],
      ["an unknown extension falls back to the shebang", ["a.txt", "#!/usr/bin/ruby"], "ruby"],
      ["a known name wins over the shebang", ["a.rb", "#!/bin/sh"], "ruby"],
      ["no path, a shebang", [nil, "#!/usr/bin/ruby"], "ruby"],
      ["no path, no shebang", [nil, ""], ""]
    ]) { |input| D::Filetype.detect(path_of(input[0]), input[1].to_s) }

    # A program name loses the version that ends it, cut by bytes, so a
    # name with a multi-byte character loses its version too. Each input
    # is a one-element list, as the table above takes its inputs.
    t.cases([
      ["a versioned name", ["ruby3.4"], "ruby"],
      ["a bare name", ["ruby"], "ruby"],
      ["a version after a multi-byte name", ["pyth\u00f6n3"], "pyth\u00f6n"],
      ["a multi-byte name with a dotted version", ["r\u00fcby2.7.1"], "r\u00fcby"],
      ["only digits", ["3.4"], ""],
      ["the empty name", [""], ""]
    ]) { |input| D::Filetype.program_name(input[0].to_s) }

    # A buffer detects its filetype when it is made and when it is renamed;
    # the syntax follows the filetype.
    b = D::Buffer.from_text("x = 1\n", "a.rb")
    t.assert_equal(["ruby", "ruby"], [b.filetype, b.syntax], "a buffer of a.rb is ruby")
    b.rename("a.txt")
    t.assert_equal(["", ""], [b.filetype, b.syntax], "renaming it to a.txt clears the filetype")
    s = D::Buffer.from_text("#!/usr/bin/env ruby\nputs 1\n", "tool")
    t.assert_equal("ruby", s.filetype, "a shebang names the filetype")
    s.assign_filetype("")
    t.assert_equal(["", ""], [s.filetype, s.syntax], "assign_filetype sets both")
    e = D::Buffer.from_text("", nil)
    t.assert_equal("", e.filetype, "an empty buffer has none")

    t.finish
  end
end

DomainFiletypeTest.main if __FILE__ == $0
