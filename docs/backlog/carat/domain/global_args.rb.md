# Backlog: carat/domain/global_args.rb

### GlobalArgs.parse keeps a blank-only check no caller can reach
- Location: carat/domain/global_args.rb:33
- Why: the only caller passes ExCommand#literal, which already has its leading blanks removed, so a blank-only text never arrives and text.strip.empty? acts as text.empty?; the comment states a rule that no test covers. Left in place because removing it would change what a direct call of GlobalArgs.parse with " " returns.
- Fix: keep text.empty? and drop the blank-only clause from the comment, or add a test/domain_global.rb row for a blank-only text.
- Also: test/domain_global.rb
- Category: editor
- Added: 2026-11-18
