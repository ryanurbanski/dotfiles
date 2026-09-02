; extends

; Same gap as ecma/lua: upstream json/folds.scm doesn't capture comments. tree-sitter-json
; parses /* */ comments permissively (JSONC-style) even though strict JSON has none, so a
; multi-line block comment is possible and worth folding; restrict to ones spanning more than
; one line, same as the other two.
((comment) @fold
  (#match? @fold "\n"))
