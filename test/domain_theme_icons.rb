require_relative "../carat/domain/themes"
require_relative "../carat/testing"

# The test is this module's main. test/runner/run_all.rb runs it by name
# with every other test in one program; the guard at the end runs it when
# the file is compiled on its own (make test-one).
#
# The file icons' quiet colors: in every palette every file-icon group
# is DIM and the folder's FAINT, no background of its own and no
# attribute, at 24 bits and 256 colors: the glyph carries the type.
module DomainThemeIconsTest
  D = Carat::Domain
  H = D::Highlight
  S = D::Themes

  # The file-icon groups but the folder's.
  FILE_ICONS = [H::ICON_DEFAULT, H::ICON_SYMLINK, H::ICON_RUBY, H::ICON_JSON, H::ICON_MARKDOWN, H::ICON_TOML, H::ICON_MAKEFILE, H::ICON_SHELL, H::ICON_C, H::ICON_YAML, H::ICON_GIT, H::ICON_LOCK]

  # A group's foreground at 24 bits and 256 colors, then whether it draws
  # on the editor's own ground and its attributes at both depths.
  #: (Carat::Domain::Theme, Integer) -> Array[Integer]
  def self.icon_look(theme, id)
    plain = theme.bg(id) == theme.bg(H::NORMAL) && theme.bg256(id) == theme.bg256(H::NORMAL) ? 1 : 0
    [theme.fg(id), theme.fg256(id), plain, theme.attr(id), theme.attr16(id)]
  end

  # What a role's row of a palette draws: its 24-bit color, its 256
  # index, the editor's own ground, no attribute. The palette is a flat
  # array of fours, the role then its three values.
  #: (Array[Integer], Integer) -> Array[Integer]
  def self.role_look(palette, role)
    i = 0
    while i + 3 < palette.length
      return [palette[i + 1], palette[i + 2], 1, 0, 0] if palette[i] == role
      i += 4
    end
    [-1, -1, 1, 0, 0]
  end

  #: () -> void
  def self.main
    t = Carat::Testing.new("domain_theme_icons")

    # Scenario "The icons are quiet": the file-icon rows are shared by every
    # palette, so each shipped palette draws them dim and the folder faint.
    S::NAMES.each do |name|
      palette = S::PALETTES[S::NAMES.index(name).to_i]
      theme = S.find(name, "theme", "")
      dim = role_look(palette, S::DIM)
      faint = role_look(palette, S::FAINT)
      FILE_ICONS.each do |id|
        t.assert_equal(dim, icon_look(theme, id), "#{name}: #{H::NAMES[id]} is DIM on the editor's ground")
      end
      t.assert_equal(faint, icon_look(theme, H::ICON_FOLDER), "#{name}: DevIconFolder is FAINT on the editor's ground")
    end

    t.finish
  end
end

DomainThemeIconsTest.main if __FILE__ == $0
