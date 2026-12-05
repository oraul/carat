require_relative "diagnostic_list"
require_relative "control_text"

module Carat
  module Domain
    # What git and the language services report on the status bar, empty
    # until they fill it: the current branch ("" for none), the current
    # buffer's diagnostics counts by severity, and the language server's
    # name ("" for none) with its state, :none, :starting, :ready,
    # :indexing, :stopped, :crashed, or :untrusted (configured but not
    # started, the directory not trusted), and the label the bar draws, built
    # once by set_lsp so a render allocates nothing for it, and the long
    # work that runs: its title, the label drawn (the title and its
    # message, built once per report), its percent (-1 for none), and the
    # reports counted, when the work started and ended, the time of the last
    # report or advance, and the spinner frame last drawn (-1 for none): the
    # segment shows once the work has run SHOW_DELAY seconds and stays
    # MIN_SHOWN seconds after it ends. The status bar draws an empty slot in
    # no cells. A Struct record: mutable, with a
    # reader and a writer per member.
    class StatusSlots < Struct.new(:branch, :errors, :warnings, :infos, :hints, :lsp_name, :lsp_state, :lsp_label, :progress_title, :progress_label, :progress_percent, :progress_step, :progress_started, :progress_ended, :progress_now, :progress_drawn, keyword_init: true)
      CRASH_HINT = "crashed :LspRestart"
      UNTRUSTED_HINT = "untrusted :LspStart"
      PROGRESS_LIMIT = 40
      # The seconds a progress runs before the status bar shows it, the
      # seconds a shown one stays after it ends, so work that comes and
      # goes on every buffer switch never blinks, and the seconds a spinner
      # frame lasts, 4 frames a second.
      SHOW_DELAY = 0.3
      MIN_SHOWN = 0.5
      FRAME_SECONDS = 0.25

      # @rbs @branch: String
      # @rbs @errors: Integer
      # @rbs @warnings: Integer
      # @rbs @infos: Integer
      # @rbs @hints: Integer
      # @rbs @lsp_name: String
      # @rbs @lsp_state: Symbol
      # @rbs @lsp_label: String
      # @rbs @progress_title: String
      # @rbs @progress_label: String
      # @rbs @progress_percent: Integer
      # @rbs @progress_step: Integer
      # @rbs @progress_started: Float
      # @rbs @progress_ended: Float
      # @rbs @progress_now: Float
      # @rbs @progress_drawn: Integer

      # Every slot empty.
      #: () -> void
      def initialize
        super(branch: "", errors: 0, warnings: 0, infos: 0, hints: 0, lsp_name: "", lsp_state: :none, lsp_label: "", progress_title: "", progress_label: "", progress_percent: -1, progress_step: 0, progress_started: -1.0, progress_ended: -1.0, progress_now: 0.0, progress_drawn: -1)
      end

      # Shows a server's name in a state, with the percent when indexing;
      # an empty name empties the slot. Answers whether the slot changed.
      #: (String, Symbol, Integer) -> bool
      def set_lsp(name, state, percent)
        label = StatusSlots.label(name, state, percent)
        return false if name == lsp_name && state == lsp_state && label == lsp_label
        self.lsp_name = name
        self.lsp_state = name.empty? ? :none : state
        self.lsp_label = label
        true
      end

      # Shows long work at the time now: an empty title keeps the last one, a
      # percent below 0 keeps the last percent; the label is the title, then
      # the message when there is one, on one line without escape sequences,
      # cut to PROGRESS_LIMIT bytes. The first report of work starts its
      # clock, unless a shown segment still holds from work that just ended,
      # which the new work continues.
      #: (String, String, Integer, Float) -> void
      def set_progress(title, message, percent, now)
        self.progress_now = now
        if progress_step == 0
          held = progress_ended >= 0.0 && now - progress_ended < MIN_SHOWN
          self.progress_started = now unless held
          self.progress_ended = -1.0
        end
        self.progress_title = title unless title.empty?
        label = message.empty? ? progress_title : "#{progress_title} #{message}"
        self.progress_label = ControlText.plain(label, PROGRESS_LIMIT).strip
        self.progress_percent = percent > 100 ? 100 : percent if percent >= 0
        self.progress_step = progress_step + 1
      end

      # Ends the long work at the time now. Work that was shown stays, with
      # its label, until MIN_SHOWN seconds have passed (advance drops it);
      # work that never was shown leaves nothing.
      #: (Float) -> void
      def clear_progress(now)
        self.progress_now = now
        return if progress_step == 0
        shown = progress_shown?
        self.progress_step = 0
        self.progress_percent = -1
        if shown
          self.progress_ended = now
        else
          forget_progress
        end
      end

      # Moves the clock of the progress to now: drops a shown segment whose
      # hold has run out, and answers whether the spinner frame drawn (or
      # the segment's showing) changed since the last advance. steady is
      # option.reducedmotion, which holds one frame.
      #: (Float, bool) -> bool
      def advance(now, steady)
        self.progress_now = now
        forget_progress if progress_step == 0 && progress_ended >= 0.0 && now - progress_ended >= MIN_SHOWN
        frame = progress_frame(steady)
        changed = frame != progress_drawn
        self.progress_drawn = frame
        changed
      end

      # Whether long work is running.
      #: () -> bool
      def progress?
        progress_step > 0
      end

      # Whether the segment is drawn at the clock's time: work that has run
      # SHOW_DELAY seconds, or that ended less than MIN_SHOWN seconds ago
      # after it was shown.
      #: () -> bool
      def progress_shown?
        return progress_now - progress_started >= SHOW_DELAY if progress_step > 0
        progress_ended >= 0.0 && progress_now - progress_ended < MIN_SHOWN
      end

      # The spinner frame at the clock's time: the count of quarter seconds
      # since the clock began, 0 when steady, -1 when the segment is not
      # drawn. The status bar takes it modulo the frames of its set.
      #: (bool) -> Integer
      def progress_frame(steady)
        return -1 unless progress_shown?
        steady ? 0 : (progress_now / FRAME_SECONDS).to_i
      end

      # The seconds until the drawn state may change, for the loop's wait,
      # or -1.0 for never: the show delay of work not yet shown, then the
      # next frame unless steady, and the end of a hold.
      #: (Float, bool) -> Float
      def progress_wake(now, steady)
        if progress_step > 0
          left = progress_started + SHOW_DELAY - now
          return left if left > 0.0
          return steady ? -1.0 : next_frame(now)
        end
        return -1.0 if progress_ended < 0.0
        left = progress_ended + MIN_SHOWN - now
        return -1.0 if left <= 0.0
        frame = next_frame(now)
        steady || left < frame ? left : frame
      end

      # The seconds from now to the next spinner frame.
      #: (Float) -> Float
      def next_frame(now)
        ((now / FRAME_SECONDS).to_i + 1) * FRAME_SECONDS - now
      end

      # Empties the progress slots and its clock.
      #: () -> void
      def forget_progress
        self.progress_title = ""
        self.progress_label = ""
        self.progress_percent = -1
        self.progress_started = -1.0
        self.progress_ended = -1.0
      end

      # The text of the lsp slot: the name, then the state's words.
      #: (String, Symbol, Integer) -> String
      def self.label(name, state, percent)
        return "" if name.empty?
        return "#{name} starting" if state == :starting
        return "#{name} indexing #{percent}%" if state == :indexing
        return "#{name} stopped" if state == :stopped
        hint = StatusSlots.hint(state)
        return "#{name} #{hint}" unless hint.empty?
        name
      end

      # The command a state names after the server: the restart of a crash,
      # the start of an untrusted directory, else nothing.
      #: (Symbol) -> String
      def self.hint(state)
        return CRASH_HINT if state == :crashed
        return UNTRUSTED_HINT if state == :untrusted
        ""
      end

      # Counts a buffer's diagnostics by severity into the four counts;
      # answers whether a count changed.
      #: (DiagnosticList) -> bool
      def count_diagnostics(list)
        counts = [0, 0, 0, 0, 0]
        i = 0
        while i < list.count
          diagnostic = list.at(i)
          if diagnostic.error?
            counts[1] += 1
          else
            counts[diagnostic.severity] += 1
          end
          i += 1
        end
        return false if counts[1] == errors && counts[2] == warnings && counts[3] == infos && counts[4] == hints
        self.errors = counts[1]
        self.warnings = counts[2]
        self.infos = counts[3]
        self.hints = counts[4]
        true
      end

      # Whether any diagnostics count is above zero.
      #: () -> bool
      def diagnostics?
        errors > 0 || warnings > 0 || infos > 0 || hints > 0
      end

      # Whether a language server is named, so the lsp slot shows.
      #: () -> bool
      def lsp?
        !lsp_name.empty?
      end
    end
  end
end
