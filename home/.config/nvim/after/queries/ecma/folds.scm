; extends

; nvim-treesitter's upstream ecma/folds.scm (inherited by javascript/typescript/tsx) doesn't
; capture comments at all -- confirmed empty otherwise, a multi-line /** JSDoc */ block gets
; foldlevel=0 like plain code. `comment` covers both "//" and "/* */" styles; restrict to ones
; that actually span more than one line so single-line comments don't get a (useless) fold.
((comment) @fold
  (#match? @fold "\n"))
