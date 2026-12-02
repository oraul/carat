# frozen_string_literal: true

# Writes Spinel's lib/spinel_rt_responds_generated.h to standard output
# with no Ruby interpreter: make spinel-header compiles this program with
# the installed Spinel and runs it on the checkout at SPINEL_REF.
#
#   gen_respond_to_tables SPINEL_SRC > spinel_rt_responds_generated.h
#
# Spinel's own generator, tools/gen_respond_to_tables.rb, is a CRuby
# script: it requires tools/builtin_row_gen.rb, which loads prism, json,
# and digest for its probes and does not compile with Spinel. The header
# needs only the part of the files that reads text: the rows of
# src/builtin_ops.c's bop_rows[] and src/builtin_zero_ops.inc, the
# receiver families of builtin_row_gen.rb that serve them, the
# hand-kept arrays of lib/sp_poly_cold.c, and the own public methods of
# src/core_class_methods.inc. This program is that part, with the same
# patterns, exclusions, coverage checks, and output; it wrote the header
# that CRuby wrote at 001419ff byte for byte, and ported the generator of
# 13ec4862, whose core families come from src/core_class_methods.inc and
# whose hand-kept arrays moved from lib/spinel_rt.h to lib/sp_poly_cold.c.
# A Spinel bump whose generator changes ports the change here in the
# same pull request.
module GenRespondToTables
  # The families the header holds an array for, in its order.
  FAMILIES = ["Array", "Hash", "String", "Integer", "Float"].freeze

  # builtin_row_gen.rb's FAMILIES: the bop_rows kinds each family serves,
  # in its order, for the families the header and the coverage checks
  # read. TY_POLY's rows are String's and Symbol's boxed faces.
  KINDS = {
    "Integer" => ["TY_INT", "BOP_IVAR_LESS"],
    "Float" => ["TY_FLOAT"],
    "String" => ["TY_STRING", "TY_POLY", "BOP_IVAR_LESS"],
    "Symbol" => ["TY_SYMBOL", "TY_POLY"],
    "Array" => ["BOP_ANY_ARRAY"],
    "Hash" => ["BOP_ANY_HASH"],
    "Range" => ["TY_RANGE"],
    "Range(Float)" => ["TY_FLOAT_RANGE"],
    "Range(String)" => ["TY_STR_RANGE"],
    "Proc" => ["TY_PROC"],
    "Exception" => ["TY_EXCEPTION"],
  }.freeze

  # Rows a family's kinds hold that are not that class's methods: the
  # two-argument pack is Array#pack's row under TY_POLY.
  FALSE_POSITIVE = { "String" => ["pack"] }.freeze

  # The shared arrays sp_poly_responds_builtin_ex already ORs in for
  # each family; a name they hold is not repeated in the generated one.
  # enumm is the Enumerable family below, not a hand-kept array.
  SHARED_ARRAYS = {
    "Array" => ["uni", "enumm"],
    "Hash" => ["uni", "enumm"],
    "String" => ["uni"],
    "Integer" => ["uni", "numm"],
    "Float" => ["uni", "numm"],
  }.freeze

  # Core classes and modules whose arrays are generated from the own
  # public methods of src/core_class_methods.inc: the family, the classes
  # whose methods it holds, and the extra names it adds.
  class CoreFamily
    attr_reader :name #: String
    attr_reader :classes #: Array[String]
    attr_reader :extras #: Array[String]

    #: (name: String, classes: Array[String], extras: Array[String]) -> void
    def initialize(name:, classes:, extras:)
      @name = name
      @classes = classes
      @extras = extras
    end
  end

  CORE_FAMILIES = [
    CoreFamily.new(name: "Enumerable", classes: ["Enumerable"], extras: ["each", "size"]),
    CoreFamily.new(name: "Symbol", classes: ["Symbol", "Comparable"], extras: []),
    CoreFamily.new(name: "Proc", classes: ["Proc"], extras: []),
    CoreFamily.new(name: "Time", classes: ["Time", "Comparable"], extras: []),
    CoreFamily.new(name: "Method", classes: ["Method"], extras: []),
    CoreFamily.new(name: "UnboundMethod", classes: ["UnboundMethod"], extras: []),
    CoreFamily.new(name: "Regexp", classes: ["Regexp"], extras: []),
    CoreFamily.new(name: "MatchData", classes: ["MatchData"], extras: []),
    CoreFamily.new(name: "Complex", classes: ["Complex", "Numeric"], extras: []),
    CoreFamily.new(name: "Rational", classes: ["Rational", "Numeric", "Comparable"], extras: []),
    CoreFamily.new(name: "NilClass", classes: ["NilClass"], extras: []),
    CoreFamily.new(name: "TrueClass", classes: ["TrueClass"], extras: []),
  ].freeze

  # Methods of core_class_methods.inc that Spinel refuses at compile time
  # or does not dispatch on boxed receivers, per family.
  CORE_EXCLUDES = {
    "Proc" => ["ruby2_keywords"],
    "Complex" => ["singleton_method_added"],
    "Rational" => ["singleton_method_added", "step"],
  }.freeze

  RANGE_FAMILIES = ["Range", "Range(Float)", "Range(String)"].freeze
  RANGE_FALSE_POSITIVE = ["reverse", "join", "index"].freeze
  # Rows the TY_POLY kind attributes to Symbol that are String's boxed
  # transforms (or Array#pack's), not Symbol methods.
  SYMBOL_FALSE_POSITIVE = ["dump", "undump", "pack", "b", "scrub", "encode", "strip", "lstrip", "rstrip",
                           "chomp", "chop", "to_str"].freeze

  ROW = /\{\s*(\w+),\s*"((?:[^"\\]|\\.)*)",\s*(-?\w+),\s*(-?\w+),\s*(BF_\w+)/
  ZERO_IO = /\ABZ_IO\("([^"]+)",\s*\w+,\s*\w+,\s*(\d+)/
  ZERO_STR = /\ABZ_STR\("([^"]+)",\s*\w+,\s*\w+,\s*(\d+),\s*(\w+)/
  QUOTED = /"((?:[^"\\]|\\.)*)"/
  GATED = /strcmp\(m, "([^"]+)"\)/

  # One bop_rows row: the kind of receiver and the method name.
  class Row
    attr_reader :kind #: String
    attr_reader :name #: String

    #: (kind: String, name: String) -> void
    def initialize(kind:, name:)
      @kind = kind
      @name = name
    end
  end

  # The header's text for the checkout at root, or raises with what a
  # human has to add to lib/sp_poly_cold.c by hand.
  #: (String) -> String
  def self.generate(root)
    rows = rows_of(root)
    text = File.read(File.join(root, "lib/sp_poly_cold.c")).to_s
    ccm = File.read(File.join(root, "src/core_class_methods.inc")).to_s
    uni = array_literal_names(text, "uni")
    numm = array_literal_names(text, "numm")
    own = core_methods(ccm, "CCM", ", 1)")
    undefined = core_methods(ccm, "CCU", ")")
    core = {}
    CORE_FAMILIES.each do |family|
      excluded = CORE_EXCLUDES.fetch(family.name, []) + names_of(undefined, family.classes[0].to_s)
      names = []
      family.classes.each { |klass| names.concat(names_of(own, klass)) }
      names.concat(family.extras)
      core[family.name] = names.reject { |name| uni.include?(name) || excluded.include?(name) }.sort.uniq
    end
    enumm = core.fetch("Enumerable")
    check(rows, ["Proc"], uni + core.fetch("Proc"), "Proc", "procm[]/uni[]", "procm[]")
    check(rows, RANGE_FAMILIES, uni + enumm + array_literal_names(text, "rngm") + RANGE_FALSE_POSITIVE, "Range", "rngm[]/enumm[]/uni[]", "rngm[]")
    check(rows, ["Symbol"], uni + core.fetch("Symbol") + SYMBOL_FALSE_POSITIVE, "Symbol", "symm[]/uni[]", "symm[]")
    check(rows, ["Exception"], uni + array_literal_names(text, "excm") + exception_gated_names(text), "Exception", "excm[]/the subclass-gating if-chain/uni[]", "excm[] or the if-chain")
    out = +"/* Generated by tools/gen_respond_to_tables.rb from src/builtin_ops.c's\n" \
           " * bop_rows[] and src/core_class_methods.inc. Do not edit by hand --\n" \
           " * regenerate via Makefile.\n" \
           " */\n"
    FAMILIES.each do |family|
      shared = []
      SHARED_ARRAYS.fetch(family).each do |array|
        shared.concat(uni) if array == "uni"
        shared.concat(enumm) if array == "enumm"
        shared.concat(numm) if array == "numm"
      end
      excluded = FALSE_POSITIVE.fetch(family, []) + shared
      names = family_names(rows, [family]).reject { |name| excluded.include?(name) }.sort.uniq
      render(out, family, names)
    end
    CORE_FAMILIES.each { |family| render(out, family.name, core.fetch(family.name)) }
    out
  end

  # One array of the header.
  #: (String, String, Array[String]) -> void
  def self.render(out, family, names)
    out << "static const char *const sp_gen_responds_#{family.downcase}[] = {\n"
    names.each { |name| out << "  #{name.inspect},\n" }
    out << "  NULL\n};\n"
  end

  # The class and method names of the CCM (own public methods) or CCU
  # (undefined methods) lines of src/core_class_methods.inc, as class,
  # name pairs flattened into one array.
  #: (String, String, String) -> Array[String]
  def self.core_methods(text, tag, tail)
    pairs = []
    text.each_line do |line|
      next unless line.start_with?("#{tag}(\"") && line.rstrip.end_with?(tail)
      quoted = line.scan(QUOTED)
      next if quoted.length < 2
      pairs << quoted[0][0].to_s
      pairs << quoted[1][0].to_s
    end
    pairs
  end

  # The names core_methods paired with klass.
  #: (Array[String], String) -> Array[String]
  def self.names_of(pairs, klass)
    names = []
    i = 0
    while i + 1 < pairs.length
      names << pairs[i + 1].to_s if pairs[i] == klass
      i += 2
    end
    names
  end

  # builtin_row_gen.rb's rows: every bop_rows entry, then the BZ_IO and
  # BZ_STR lines of builtin_zero_ops.inc.
  #: (String) -> Array[untyped]
  def self.rows_of(root)
    path = File.join(root, "src/builtin_ops.c")
    src = File.read(path).to_s
    start = src.index("static const BuiltinOp bop_rows[] = {")
    raise "no bop_rows in #{path}" if start.nil?
    stop = src.index("\n};", start)
    raise "bop_rows in #{path} has no closing };" if stop.nil?
    out = []
    src[start...stop].to_s.scan(ROW).each do |match|
      out << Row.new(kind: match[0].to_s, name: unescape(match[1].to_s))
    end
    File.read(File.join(root, "src/builtin_zero_ops.inc")).to_s.each_line do |line|
      io = ZERO_IO.match(line)
      if io
        out << Row.new(kind: "TY_IO", name: io[1].to_s)
      else
        str = ZERO_STR.match(line)
        out << Row.new(kind: "TY_STRING", name: str[1].to_s) if str
      end
    end
    raise "no rows parsed" if out.size < 100
    out
  end

  # The names of the rows any of families serves, compiler-internal
  # names left out, each once.
  #: (Array[untyped], Array[String]) -> Array[String]
  def self.family_names(rows, families)
    names = []
    rows.each do |row|
      served = families.any? { |family| KINDS.fetch(family).include?(row.kind) }
      names << row.name if served && !internal?(row.name)
    end
    names.uniq
  end

  # builtin_row_gen.rb's INTERNAL_NAME, /\A__(?!.*__\z)/: a leading
  # double underscore not closed by another (__bivar_get, not __id__).
  #: (String) -> bool
  def self.internal?(name)
    name.start_with?("__") && !name[2, name.length - 2].to_s.end_with?("__")
  end

  # A family whose rows the hand-kept arrays must already cover.
  #: (Array[untyped], Array[String], Array[String], String, String, String) -> void
  def self.check(rows, families, covered, family, arrays, target)
    missing = family_names(rows, families).reject { |name| covered.include?(name) }
    return if missing.empty?

    raise "bop_rows now has #{family} method(s) #{arrays} in lib/sp_poly_cold.c don't cover: " \
          "#{missing.join(", ")}. Add them to #{target} by hand (#{family} is not generated)."
  end

  # The strcmp(m, "...") names of sp_poly_responds_builtin_ex's Exception arm.
  #: (String) -> Array[String]
  def self.exception_gated_names(text)
    start = text.index("v.cls_id == SP_BUILTIN_EXCEPTION")
    raise "no Exception arm found in lib/sp_poly_cold.c" if start.nil?
    stop = text.index(/return 0;\s*\}/, start)
    raise "Exception arm in lib/sp_poly_cold.c has no closing `return 0; }`" if stop.nil?
    names = []
    text[start...stop].to_s.scan(GATED).each { |match| names << match[0].to_s }
    names.uniq
  end

  # The string literals of `static const char *const NAME[] = { ... };`.
  #: (String, String) -> Array[String]
  def self.array_literal_names(text, array_name)
    start = text.index("static const char *const #{array_name}[] = {")
    raise "no #{array_name}[] array found in lib/sp_poly_cold.c" if start.nil?
    stop = text.index("};", start)
    raise "#{array_name}[] array in lib/sp_poly_cold.c has no closing };" if stop.nil?
    names = []
    text[start...stop].to_s.scan(QUOTED).each { |match| names << unescape(match[0].to_s) }
    names
  end

  # A C string literal's body with each backslash escape read as the
  # character after it, as gsub(/\\(.)/, '\1') does.
  #: (String) -> String
  def self.unescape(text)
    return text unless text.include?("\\")

    out = +""
    index = 0
    while index < text.length
      char = text[index, 1].to_s
      if char == "\\" && index + 1 < text.length
        out << text[index + 1, 1].to_s
        index += 2
      else
        out << char
        index += 1
      end
    end
    out
  end

  #: (Array[String]) -> Integer
  def self.main(argv)
    if argv.size != 1
      warn "usage: gen_respond_to_tables SPINEL_SRC"
      return 2
    end
    print generate(argv[0].to_s)
    0
  rescue StandardError => e
    warn "gen_respond_to_tables: #{e.message}"
    1
  end
end

exit GenRespondToTables.main(ARGV)
