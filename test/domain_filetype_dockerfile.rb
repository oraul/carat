require_relative "../carat/domain/buffer"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainFiletypeDockerfileTest
  D = Carat::Domain

  # A table row's values are untyped, and an untyped argument would widen
  # the detector's parameter for the whole program, so the path is
  # converted here.
  #: (untyped) -> String # a table value is mixed
  def self.path_of(value)
    value.to_s
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_filetype_dockerfile")

    # Rows are [label, path, expected]: the whole names, the names with a
    # suffix after a dot, and the .dockerfile extension.
    t.table([
      ["Dockerfile", "Dockerfile", "dockerfile"],
      ["Containerfile", "Containerfile", "dockerfile"],
      ["Dockerfile in a directory", "/src/app/Dockerfile", "dockerfile"],
      ["Dockerfile.dev", "Dockerfile.dev", "dockerfile"],
      ["Containerfile.dev", "Containerfile.dev", "dockerfile"],
      ["a suffix of two words", "ci/Dockerfile.prod.eu", "dockerfile"],
      ["an .dockerfile extension", "app.dockerfile", "dockerfile"],
      ["an .dockerfile in a directory", "build/web.dockerfile", "dockerfile"],
      ["a dot after the name and nothing else", "Dockerfile.", ""],
      ["a name that only ends so", "MyDockerfile", ""],
      ["a name that only starts so", "Dockerfiles", ""],
      ["the name is case sensitive", "dockerfile", ""],
      ["a dot file", ".dockerfile", ""],
      ["a suffix that looks like an extension", "Dockerfile.txt", "dockerfile"],
      ["a ruby file stays ruby", "lib/a.rb", "ruby"],
      ["a text file has none", "notes.txt", ""]
    ]) { |path| D::Filetype.detect(path_of(path), "") }

    # A buffer takes the type when it is made, loses it when it is renamed
    # away, and :set filetype assigns it.
    b = D::Buffer.from_text("FROM base\n", "Dockerfile")
    t.assert_equal(["dockerfile", "dockerfile"], [b.filetype, b.syntax], "a buffer of Dockerfile is dockerfile")
    b.rename("a.txt")
    t.assert_equal(["", ""], [b.filetype, b.syntax], "renaming it to a.txt clears the filetype")
    b.rename("Containerfile.dev")
    t.assert_equal("dockerfile", b.filetype, "renaming it to Containerfile.dev sets the filetype")
    c = D::Buffer.from_text("FROM base\n", "build.sh")
    c.assign_filetype("dockerfile")
    t.assert_equal(["dockerfile", "dockerfile"], [c.filetype, c.syntax], "assign_filetype chooses dockerfile")

    t.finish
  end
end

DomainFiletypeDockerfileTest.main if __FILE__ == $0
