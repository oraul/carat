require_relative "../carat/domain/file_uri"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The file URI a language server names a document by: the path of a URI
# decoded, a path encoded.
module DomainFileUriTest
  D = Carat::Domain
  FILE = "file:" + "//"

  # The path of the URI made of the scheme and the rest given.
  #: (untyped) -> String # a table value is mixed
  def self.path(rest)
    D::FileUri.path_of(FILE + rest.to_s)
  end

  # The URI of a path.
  #: (untyped) -> String # a table value is mixed
  def self.uri(path)
    D::FileUri.uri_of(path.to_s)
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_file_uri")

    # The path of a file URI, "" for what is no path to a file. Rows are
    # [label, the URI after the scheme, the path].
    t.table([
      ["an absolute path", "/project/a.rb", "/project/a.rb"],
      ["a percent escape is decoded", "/project/a%20b.rb", "/project/a b.rb"],
      ["an escaped dot of a name", "/project/b%2Erb", "/project/b.rb"],
      ["lower case hexadecimal digits", "/project/a%2fb", "/project/a/b"],
      ["a two-byte character", "/project/caf%C3%A9.rb", "/project/café.rb"],
      ["a three-byte character", "/project/%E4%B8%AD.rb", "/project/中.rb"],
      ["a four-byte character", "/project/%F0%9F%98%80.rb", "/project/\u{1F600}.rb"],
      ["an overlong two-byte form of a dot", "/project/a%C0%AEb", ""],
      ["a surrogate", "/project/a%ED%A0%80b", ""],
      ["a byte above U+10FFFF", "/project/a%F4%90%80%80b", ""],
      ["a lone continuation byte", "/project/a%80b", ""],
      ["a truncated sequence", "/project/a%C3", ""],
      ["a sequence cut by a plain byte", "/project/a%C3b", ""],
      ["a byte that is no UTF-8", "/project/a%FFb", ""],
      ["a malformed escape", "/project/a%2", ""],
      ["a non-hexadecimal escape", "/project/a%zzb", ""],
      ["an escaped NUL", "/project/a%00.rb", ""],
      ["an escaped newline", "/project/a%0A.rb", ""],
      ["an escaped ESC", "/project/a%1B[31m.rb", ""],
      ["an escaped DEL", "/project/a%7F.rb", ""],
      ["a raw control byte", "/project/a\u0001.rb", ""],
      ["a raw non-ASCII byte", "/project/café.rb", ""],
      ["a dot segment", "/project/./a.rb", ""],
      ["a dot-dot segment", "/project/lib/../a.rb", ""],
      ["an escaped dot-dot segment", "/project/lib/%2E%2E/a.rb", ""],
      ["a relative path", "relative/x.rb", ""],
      ["no path", "", ""]
    ]) do |rest|
      path(rest)
    end

    t.assert_equal(["", ""], [D::FileUri.path_of("untitled:x"), D::FileUri.path_of("http:" + "//" + "/project/a.rb")], "another scheme is no file")
    t.assert_equal("", D::FileUri.path_of(FILE + "/" + "a" * 5000), "a path over the limit is refused")

    # The URI of an absolute path: every byte but the unreserved ones and
    # the slashes escaped, upper case digits. Rows are [label, path, the
    # rest of the URI after the scheme].
    t.table([
      ["a plain path", "/project/a.rb", FILE + "/project/a.rb"],
      ["a space", "/project/a b.rb", FILE + "/project/a%20b.rb"],
      ["unreserved bytes", "/a-b_c~d.e", FILE + "/a-b_c~d.e"],
      ["a two-byte character", "/project/café.rb", FILE + "/project/caf%C3%A9.rb"],
      ["a percent sign", "/project/50%.rb", FILE + "/project/50%25.rb"]
    ]) do |path|
      uri(path)
    end

    # What the encoder writes, the decoder reads back.
    t.assert_equal(["/project/a b/café \u{1F600}.rb", "/a%b"], [D::FileUri.path_of(D::FileUri.uri_of("/project/a b/café \u{1F600}.rb")), D::FileUri.path_of(D::FileUri.uri_of("/a%b"))], "a path survives the encoding")

    t.finish
  end
end

DomainFileUriTest.main if __FILE__ == $0
