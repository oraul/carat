require_relative "../carat"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The keys dropped after a paste's end mark are those of the same feed:
# a key cut short at the end of that feed stays pending, and its rest,
# read later, is a key again, not a dropped one.
module AdaptersKeyDecoderSplitTest
  K = Carat::Domain::Key
  Decoder = Carat::Adapters::KeyDecoder

  #: () -> void
  def self.main
    t = Carat::Testing.new("adapters_key_decoder_split")
    pa = K::PASTED

    d = Decoder.new
    t.assert_equal([97 | pa], d.feed("\e[200~a\e[201~\e"), "an Escape cut short after the end mark waits")
    t.assert_equal(true, d.pending?, "the Escape is pending")
    t.assert_equal([K::UP], d.feed("[A"), "the rest of the key, read later, is a key again")
    t.assert_equal(false, d.pending?, "nothing pending after the key")

    d = Decoder.new
    d.feed("\e[200~a\e[201~\e")
    t.assert_equal([120 | K::ALT], d.feed("x"), "an Escape and a letter read later are an Alt key")

    d = Decoder.new
    t.assert_equal([97 | pa], d.feed("\e[200~a\e[201~\e[A"), "a whole key of the same feed is still dropped")
    t.assert_equal([122], d.feed("z"), "the next feed decodes as usual")

    t.finish
  end
end

AdaptersKeyDecoderSplitTest.main if __FILE__ == $0
