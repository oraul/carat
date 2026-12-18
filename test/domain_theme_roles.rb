require_relative "../carat/domain/themes"
require_relative "../carat/testing"
require_relative "domain_theme"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
module DomainThemeRolesTest
  D = Carat::Domain
  S = D::Themes
  T = DomainThemeTest

  NAMES = ["carat-dark", "carat-light", "carat-blue dark", "carat-blue light", "one_dark", "one_light", "dark_plus", "light_plus"]

  # The eight palettes by their place in NAMES: the two arrays of
  # carat-blue are both listed, since the lookup reaches the light one by
  # a report only.
  #: (Integer) -> Array[Integer]
  def self.palette(index)
    return S::CARAT_DARK if index == 0
    return S::CARAT_LIGHT if index == 1
    return S::CARAT_BLUE_DARK if index == 2
    return S::CARAT_BLUE_LIGHT if index == 3
    return S::ONE_DARK if index == 4
    return S::ONE_LIGHT if index == 5
    return S::DARK_PLUS if index == 6
    S::LIGHT_PLUS
  end

  # The roles a palette holds no row for, by number.
  #: (Array[Integer]) -> Array[Integer]
  def self.holes(palette)
    out = []
    role = 0
    while role < S::ROLES
      out << role if T.role_row(palette, role)[0] < 0
      role += 1
    end
    out
  end

  # The ratio of a text role on a ground role of the palette at 24 bits,
  # in a list that is empty when it reaches 4.5:1.
  #: (Array[Integer], Integer, Integer) -> Array[Integer]
  def self.unreadable(palette, text, ground)
    ratio = T.contrast(T.role_row(palette, text)[0], T.role_row(palette, ground)[0])
    ratio < 450 ? [ratio] : []
  end

  # A role's row of a palette, the 24-bit color in hex.
  #: (Array[Integer], Integer) -> String
  def self.row_of_hex(palette, role)
    row = T.role_row(palette, role)
    "#{row[0].to_s(16)},#{row[1]},#{row[2]}"
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_roles")

    # Scenario: the seven new roles. ROLES grows from 50 to 57, the seven
    # new ones numbered after the old.
    t.assert_equal([57, 50, 51, 52, 53, 54, 55, 56], [S::ROLES, S::RAISE, S::RAISE_FLOAT, S::SHADOW, S::SHADOW_FG, S::RAW_FG, S::BAND, S::PILL], "ROLES is 57: RAISE, RAISE_FLOAT, SHADOW, SHADOW_FG, RAW_FG, BAND, and PILL follow the 50 roles of today")

    # Every one of the eight palettes holds all 57 roles, in four numbers
    # a row, so no role leaves a hole in a painted background; both of
    # carat-blue's arrays count.
    i = 0
    while i < NAMES.length
      t.assert_equal([228, []], [palette(i).length, holes(palette(i))], "#{NAMES[i]} holds all 57 roles")
      i += 1
    end

    # The code span and the code band read on their ground in every
    # palette: RAW_FG on RAISE and RAISE_FLOAT, the text color on BAND.
    i = 0
    while i < NAMES.length
      t.assert_equal([[], [], []], [unreadable(palette(i), S::RAW_FG, S::RAISE), unreadable(palette(i), S::RAW_FG, S::RAISE_FLOAT), unreadable(palette(i), S::FG, S::BAND)], "#{NAMES[i]}: RAW_FG reads on RAISE and RAISE_FLOAT, the text color on BAND")
      i += 1
    end

    # carat-dark and carat-light: the Glass warm values of the new roles.
    t.table([
      ["dark RAISE", [S::RAISE], "2f2b27,236,-1"],
      ["dark RAISE_FLOAT", [S::RAISE_FLOAT], "393530,-1,-1"],
      ["dark SHADOW", [S::SHADOW], "13110f,232,-1"],
      ["dark SHADOW_FG", [S::SHADOW_FG], "3a332d,236,-1"],
      ["dark RAW_FG", [S::RAW_FG], "ded6ca,-1,10"],
      ["dark BAND", [S::BAND], "2a2622,235,-1"],
      ["dark PILL", [S::PILL], "3d322b,238,4"]
    ]) { |input| row_of_hex(S::CARAT_DARK, input[0].to_i) }
    t.table([
      ["light RAISE", [S::RAISE], "eae3d8,254,-1"],
      ["light RAISE_FLOAT", [S::RAISE_FLOAT], "eae3d8,254,-1"],
      ["light SHADOW", [S::SHADOW], "e4dcd1,253,-1"],
      ["light SHADOW_FG", [S::SHADOW_FG], "c9bdad,250,-1"],
      ["light RAW_FG", [S::RAW_FG], "2e2925,-1,2"],
      ["light BAND", [S::BAND], "f2ede5,255,-1"],
      ["light PILL", [S::PILL], "dec5b1,223,4"]
    ]) { |input| row_of_hex(S::CARAT_LIGHT, input[0].to_i) }

    # The other six palettes, by the council's rule: RAISE is BG 8% toward
    # FG, RAISE_FLOAT is FLOAT 8% toward FG, SHADOW is BG 38% toward black
    # in a dark palette or 10% toward FG in a light one, SHADOW_FG is GUIDE
    # or BORDER, RAW_FG is FG with STRING's 16 index, PILL is SELECTION
    # with BLUE's 16 index (light_plus: a deeper blue than its bar, whose
    # white text would not read on the pale selection), and BAND is BG 5%
    # toward FG in OKLab (one_dark: 4%, so that the faint label keeps 3:1).
    t.table([
      ["blue dark RAISE", [S::RAISE], "292b34,-1,-1"],
      ["blue dark RAISE_FLOAT", [S::RAISE_FLOAT], "23252d,-1,-1"],
      ["blue dark SHADOW", [S::SHADOW], "111218,-1,-1"],
      ["blue dark SHADOW_FG", [S::SHADOW_FG], "30364b,-1,-1"],
      ["blue dark RAW_FG", [S::RAW_FG], "c8ccd8,-1,10"],
      ["blue dark BAND", [S::BAND], "22242e,-1,-1"],
      ["blue dark PILL", [S::PILL], "323a55,-1,12"]
    ]) { |input| row_of_hex(S::CARAT_BLUE_DARK, input[0].to_i) }
    t.table([
      ["blue light RAISE", [S::RAISE], "ebebee,-1,-1"],
      ["blue light RAISE_FLOAT", [S::RAISE_FLOAT], "dddfe5,-1,-1"],
      ["blue light SHADOW", [S::SHADOW], "e7e7ea,-1,-1"],
      ["blue light SHADOW_FG", [S::SHADOW_FG], "c9cdd9,-1,-1"],
      ["blue light RAW_FG", [S::RAW_FG], "2f3340,-1,2"],
      ["blue light BAND", [S::BAND], "f0f0f3,-1,-1"],
      ["blue light PILL", [S::PILL], "c2ccef,-1,4"]
    ]) { |input| row_of_hex(S::CARAT_BLUE_LIGHT, input[0].to_i) }
    t.table([
      ["one_dark RAISE", [S::RAISE], "32373f,-1,-1"],
      ["one_dark RAISE_FLOAT", [S::RAISE_FLOAT], "2c3037,-1,-1"],
      ["one_dark SHADOW", [S::SHADOW], "191b20,-1,-1"],
      ["one_dark SHADOW_FG", [S::SHADOW_FG], "737a8a,-1,-1"],
      ["one_dark RAW_FG", [S::RAW_FG], "abb2bf,-1,10"],
      ["one_dark BAND", [S::BAND], "2c3038,-1,-1"],
      ["one_dark PILL", [S::PILL], "3e4452,-1,12"]
    ]) { |input| row_of_hex(S::ONE_DARK, input[0].to_i) }
    t.table([
      ["one_light RAISE", [S::RAISE], "eaebeb,-1,-1"],
      ["one_light RAISE_FLOAT", [S::RAISE_FLOAT], "e1e1e3,-1,-1"],
      ["one_light SHADOW", [S::SHADOW], "e7e7e8,-1,-1"],
      ["one_light SHADOW_FG", [S::SHADOW_FG], "84868e,-1,-1"],
      ["one_light RAW_FG", [S::RAW_FG], "383a42,-1,2"],
      ["one_light BAND", [S::BAND], "efeff0,-1,-1"],
      ["one_light PILL", [S::PILL], "e5e5e6,-1,4"]
    ]) { |input| row_of_hex(S::ONE_LIGHT, input[0].to_i) }
    t.table([
      ["dark_plus RAISE", [S::RAISE], "2d2d2d,-1,-1"],
      ["dark_plus RAISE_FLOAT", [S::RAISE_FLOAT], "333334,-1,-1"],
      ["dark_plus SHADOW", [S::SHADOW], "131313,-1,-1"],
      ["dark_plus SHADOW_FG", [S::SHADOW_FG], "737373,-1,-1"],
      ["dark_plus RAW_FG", [S::RAW_FG], "d4d4d4,-1,3"],
      ["dark_plus BAND", [S::BAND], "262626,-1,-1"],
      ["dark_plus PILL", [S::PILL], "264f78,-1,12"]
    ]) { |input| row_of_hex(S::DARK_PLUS, input[0].to_i) }
    t.table([
      ["light_plus RAISE", [S::RAISE], "ebebeb,-1,-1"],
      ["light_plus RAISE_FLOAT", [S::RAISE_FLOAT], "e0e0e0,-1,-1"],
      ["light_plus SHADOW", [S::SHADOW], "e6e6e6,-1,-1"],
      ["light_plus SHADOW_FG", [S::SHADOW_FG], "858585,-1,-1"],
      ["light_plus RAW_FG", [S::RAW_FG], "0,-1,1"],
      ["light_plus BAND", [S::BAND], "eeeeee,-1,-1"],
      ["light_plus PILL", [S::PILL], "4f85,-1,4"]
    ]) { |input| row_of_hex(S::LIGHT_PLUS, input[0].to_i) }

    t.finish
  end
end

DomainThemeRolesTest.main if __FILE__ == $0
