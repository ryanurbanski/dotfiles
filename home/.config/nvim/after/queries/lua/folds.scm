; extends

; Same gap as ecma/folds.scm: upstream lua/folds.scm doesn't capture comments, so a
; multi-line --[[ ... ]] block comment gets no fold. Restrict to comments spanning more than
; one line, same as the ecma version.
((comment) @fold
  (#match? @fold "\n"))
