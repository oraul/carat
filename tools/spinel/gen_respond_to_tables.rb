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
# whose hand-kept arrays moved from lib/spinel_rt.h to lib/sp_poly_cold.c,
# and the generator of d6d4a5f0, which generates every array (Object,
# Numeric, Range, Enumerator, Exception, and the class-side tables of
# src/core_singleton_methods.inc and src/builtin_method_tables.inc) and
# reads none from lib/sp_poly_cold.c but the Exception arm's if-chain.
# Checked at 22c7b3d3: the generator of 22c7b3d3, which is the one of d6d4a5f0, unchanged
# (tools/gen_respond_to_tables.rb and tools/builtin_row_gen.rb of Spinel are
# byte for byte the same), so nothing was ported and the header it writes is
# the vendored one. A Spinel bump whose generator changes ports the change
# here in the same pull request.
module GenRespondToTables
  # The families the header holds an array for, in its order, after the
  # base families.
  FAMILIES = ["Array", "Hash", "String", "Integer", "Float"].freeze

  # The universal base surfaces, generated from src/core_class_methods.inc
  # without subtracting Object's or Kernel's methods, since Object is that
  # surface: the family and the classes whose methods it holds. Spinel's
  # script writes them first, in this order.
  class BaseFamily
    attr_reader :name #: String
    attr_reader :classes #: Array[String]

    #: (name: String, classes: Array[String]) -> void
    def initialize(name:, classes:)
      @name = name
      @classes = classes
    end
  end

  BASE_FAMILIES = [
    BaseFamily.new(name: "BasicObject", classes: ["BasicObject"]),
    BaseFamily.new(name: "Object", classes: ["Kernel", "BasicObject"]),
  ].freeze

  # Families whose methods missing from bop_rows (Integer's << and **,
  # Float's ** and to_i) are also seeded from src/core_class_methods.inc.
  CORE_SEED_FAMILIES = ["Integer", "Float"].freeze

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
    "Integer" => ["uni", "numeric"],
    "Float" => ["uni", "numeric"],
    "Range" => ["uni", "enumm"],
    "Enumerator" => ["uni", "enumm"],
    "Enumerator_Chain" => ["uni", "enumm"],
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
    CoreFamily.new(name: "Numeric", classes: ["Numeric", "Comparable"], extras: []),
    CoreFamily.new(name: "Range", classes: ["Range"], extras: []),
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
    CoreFamily.new(name: "Enumerator", classes: ["Enumerator"], extras: []),
    CoreFamily.new(name: "Enumerator_Chain", classes: ["Enumerator"], extras: []),
    CoreFamily.new(name: "Exception", classes: ["Exception"], extras: []),
  ].freeze

  # Methods of core_class_methods.inc that Spinel refuses at compile time,
  # does not dispatch on boxed receivers, or a subclass undefines in CRuby,
  # per family.
  CORE_EXCLUDES = {
    "Proc" => ["ruby2_keywords"],
    "Complex" => ["singleton_method_added"],
    "Rational" => ["singleton_method_added", "step"],
    "Enumerator" => ["+", "feed", "with_object"],
    "Enumerator_Chain" => ["+", "feed", "with_object", "next", "next_values", "peek", "peek_values"],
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

  # The names of each family, by the family's name: a hash of arrays is typed
  # untyped by Spinel, so the arrays are held by entries that name them.
  class NameTable
    # @rbs @entries: Array[NameEntry]

    #: () -> void
    def initialize
      @entries = []
    end

    # Holds the names of the family, replacing none: a family is set once.
    #: (String, Array[String]) -> void
    def []=(family, names)
      @entries << NameEntry.new(family: family, names: names)
      nil
    end

    # The names of the family, which must have been set.
    #: (String) -> Array[String]
    def fetch(family)
      @entries.each { |entry| return entry.names if entry.family == family }
      raise "no family #{family}"
    end
  end

  # A family and the names its array holds.
  class NameEntry
    attr_reader :family #: String
    attr_reader :names #: Array[String]

    #: (family: String, names: Array[String]) -> void
    def initialize(family:, names:)
      @family = family
      @names = names
    end
  end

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
  # human has to add to src/core_class_methods.inc or lib/sp_poly_cold.c
  # by hand.
  #: (String) -> String
  def self.generate(root)
    rows = rows_of(root)
    text = File.read(File.join(root, "lib/sp_poly_cold.c")).to_s
    ccm = File.read(File.join(root, "src/core_class_methods.inc")).to_s
    own = core_methods(ccm, "CCM", ", 1)")
    undefined = core_methods(ccm, "CCU", ")")
    base = NameTable.new
    BASE_FAMILIES.each do |family|
      names = []
      family.classes.each { |klass| names.concat(names_of(own, klass)) }
      base[family.name] = names.sort.uniq
    end
    uni = base.fetch("Object")
    arrays = { "uni" => uni }
    core = NameTable.new
    CORE_FAMILIES.each do |family|
      excluded = CORE_EXCLUDES.fetch(family.name, []) + names_of(undefined, family.classes[0].to_s)
      shared = []
      SHARED_ARRAYS.fetch(family.name, ["uni"]).each { |array| shared.concat(arrays.fetch(array)) }
      names = []
      family.classes.each { |klass| names.concat(names_of(own, klass)) }
      names.concat(family.extras)
      core[family.name] = names.reject { |name| shared.include?(name) || excluded.include?(name) }.sort.uniq
      arrays["enumm"] = core.fetch(family.name) if family.name == "Enumerable"
      arrays["numeric"] = core.fetch(family.name) if family.name == "Numeric"
    end
    enumm = core.fetch("Enumerable")
    check(rows, ["Proc"], uni + core.fetch("Proc"), "Proc", "sp_gen_responds_proc[]/sp_gen_responds_object[]", "")
    check(rows, RANGE_FAMILIES, uni + enumm + core.fetch("Range") + RANGE_FALSE_POSITIVE, "Range", "sp_gen_responds_range[]/sp_gen_responds_enumerable[]/sp_gen_responds_object[]", "")
    check(rows, ["Symbol"], uni + core.fetch("Symbol") + SYMBOL_FALSE_POSITIVE, "Symbol", "sp_gen_responds_symbol[]/sp_gen_responds_object[]", "")
    check(rows, ["Exception"], uni + core.fetch("Exception") + exception_gated_names(text), "Exception", "sp_gen_responds_exception[]/the subclass-gating if-chain/sp_gen_responds_object[]", "Add them to src/core_class_methods.inc (if every exception has it) or the if-chain (if only one subclass does).")
    out = +"/* Generated by tools/gen_respond_to_tables.rb from src/builtin_ops.c's\n" \
           " * bop_rows[] and src/core_class_methods.inc. Do not edit by hand --\n" \
           " * regenerate via Makefile.\n" \
           " */\n"
    BASE_FAMILIES.each { |family| render(out, family.name, base.fetch(family.name)) }
    FAMILIES.each do |family|
      shared = []
      SHARED_ARRAYS.fetch(family).each { |array| shared.concat(arrays.fetch(array)) }
      names = []
      if CORE_SEED_FAMILIES.include?(family)
        names_of(own, family).each { |name| names << name unless shared.include?(name) }
      end
      excluded = FALSE_POSITIVE.fetch(family, []) + shared
      family_names(rows, [family]).each { |name| names << name unless excluded.include?(name) }
      render(out, family, names.sort.uniq)
    end
    CORE_FAMILIES.each { |family| render(out, family.name, core.fetch(family.name)) }
    out << render_class_side(File.read(File.join(root, "src/core_singleton_methods.inc")).to_s)
    out << render_class_undef(File.read(File.join(root, "src/builtin_method_tables.inc")).to_s)
    out
  end

  # The pairs of class name and method name CSM lines hold, each pair
  # as one string, the class, a control-A, and the method, so that a plain
  # sort orders them as the pairs sort.
  #: (String) -> Array[String]
  def self.class_side_pairs(csm_text)
    pairs = []
    csm_text.each_line do |line|
      next unless line.start_with?("CSM(\"")
      quoted = line.scan(QUOTED)
      next if quoted.length < 2
      pairs << "#{quoted[0][0]}\u0001#{quoted[1][0]}"
    end
    pairs
  end

  # Each core class's or module's public methods as a value, beyond Class's
  # or Module's (src/core_singleton_methods.inc, the "Class#" and "Module#"
  # rows left out of the first array): pairs of the class's name and the
  # method's, then every class's and every module's public methods.
  #: (String) -> String
  def self.render_class_side(csm_text)
    all = class_side_pairs(csm_text)
    out = +"/* the core classes' and modules' own methods as values: name, method pairs */\n"
    out << "static const char *const sp_gen_responds_class_side[] = {\n"
    all.sort.uniq.each do |pair|
      cls, method = pair.split("\u0001")
      next if cls.to_s.end_with?("#")
      out << "  #{cls.to_s.inspect}, \"#{method}\",\n"
    end
    out << "  NULL\n};\n"
    ["Class#", "Module#"].each do |key|
      out << "static const char *const sp_gen_responds_#{key == "Class#" ? "class_univ" : "module_univ"}[] = {\n"
      names = []
      all.each do |pair|
        cls, method = pair.split("\u0001")
        names << method.to_s if cls == key
      end
      names.sort.uniq.each { |name| out << "  \"#{name}\",\n" }
      out << "  NULL\n};\n"
    end
    out
  end

  # The methods a core class's singleton undefines (Integer.new,
  # Rational.allocate), from the _su arrays of src/builtin_method_tables.inc:
  # name, method pairs.
  #: (String) -> String
  def self.render_class_undef(bmt_text)
    owner = {}
    bmt_text.each_line do |line|
      next unless line.start_with?("  { \"")
      cls = line.scan(QUOTED)[0][0].to_s
      line.scan(/\b(bmt_\w+_su)\b/).each do |match|
        owner[match[0].to_s] = cls if owner[match[0].to_s].nil?
      end
    end
    pairs = []
    bmt_text.each_line do |line|
      match = /\Astatic const char \*const (bmt_\w+_su)\[\] = \{([^}]*)\}/.match(line)
      next if match.nil?
      arr = match[1].to_s
      cls = owner[arr]
      raise "#{arr} has no row in src/builtin_method_tables.inc" if cls.nil?
      match[2].to_s.scan(QUOTED).each { |quoted| pairs << "#{cls}\u0001#{quoted[0]}" }
    end
    out = +"/* the methods a core class's singleton undefines: name, method pairs */\n"
    out << "static const char *const sp_gen_responds_class_undef[] = {\n"
    pairs.sort.uniq.each do |pair|
      cls, method = pair.split("\u0001")
      out << "  #{cls.to_s.inspect}, #{method.to_s.inspect},\n"
    end
    out << "  NULL\n};\n"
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
  #: (String) -> Array[Row]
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
  #: (Array[Row], Array[String]) -> Array[String]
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

  # A family whose rows the generated arrays must already cover; hint
  # says what a human adds when they do not.
  #: (Array[Row], Array[String], Array[String], String, String, String) -> void
  def self.check(rows, families, covered, family, arrays, hint)
    missing = family_names(rows, families).reject { |name| covered.include?(name) }
    return if missing.empty?

    message = "bop_rows now has #{family} method(s) #{arrays} don't cover: #{missing.join(", ")}."
    message = "#{message} #{hint}" unless hint.empty?
    raise message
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
