
#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.  ; #Warn  ; Enable warnings to assist with detecting common errors.
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.
;SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.


; Send Esc if capslock is pressed alone
; Maps other combinations of capslock and a key

;keyword substitutions
; ::kss::keyboard shortcut for

; MODIFIER KEYS LEGEND
; # - Windows key
; ! - Alt
; ^ - Ctrl
; + - Shift



;RUNNING CODE ============================================

SetCapsLockState AlwaysOff
CapsLock::Send {esc}
CapsLock & h::Left
CapsLock & j::Down
CapsLock & k::Up
CapsLock & l::Right
CapsLock & `;::Right
CapsLock & d::PgDn
CapsLock & u::PgUp
CapsLock & <::Send {Home}
CapsLock & >::Send {End}  

;GETTING MULTICURSOR IN VSCODE ===========================
; ^!c::Send {Alt Down} {LButton} {Alt Up}         ;works but clicks where the mouse cursor is


; CHANGE MODIFIER KEYS TO Ctrl Alt FN Win ================
LWin::LAlt
LAlt::LCtrl
LCtrl::LWin

RCtrl::LAlt
RAlt::LCtrl


; Delete whole row ========================================
; ^+<::Send {Shift Down} {BackSpace Down} {Home} {BackSpace Up} {Shift Up}
; ^+>::Send {Shift Down} {BackSpace Down} {End} {BackSpace Up} {Shift Up}

; Select whole row ========================================
^+<::Send {Shift Down} {BackSpace Down} {Home}
^+>::Send {Shift Down} {BackSpace Down} {End}


; Eventually map this to 'alt+F4' as long as chrome is not the active window LCtrl & q::!F4 ; Closing windows and programs (using the Win Key)
; ^w::^F4
; ^q::!F4
; ^w::Send {LAlt Down} {F4} {LAlt Up}
; ^q::Send {LCtrl Down} {F4} {LCtrl Up}
; ^w::^F4
; ^q::!F4

; Right click
; ^+d::RButton

; Windows Snapping
^+o::Send {LWin Down} {Up} {LWin Up} {LWin Down} {Up} {LWin Up} ; works very well but chrome uses this to open bookmark manager
; These work, but I've commented out ones that conflict with usefull vsCode commands
; ^+h::Send {LWin Down} {Left} {LWin Up} {esc}
; ^+j::Send {LWin Down} {Left} {LWin Up}  {esc}          
; ^+k::Send {LWin Down} {Right} {LWin Up} {esc}
; ^+l::Send {LWin Down} {Right} {LWin Up} {esc}
; ^+m::Send {LWin Down} {Down} {Down} {LWin Up}


; Attempt to make control-alt work like windows key
^!t::Send {LWin Down} {t} {LWin Up}  
>^>!t::Send {LWin Down} {t} {LWin Up}  


; easier to see window options (ie. close, move, resize)
RCtrl & Space::Send {RAlt down} {Space} {RAlt up}
; done natively with 'shift+f4'

; easier closing
; RCtrl & F4::Send {RAlt down} {F4} {RAlt up}

; Macro to launch dev repo
; ^+\::Run, PowerShell "cd ~"
; PowerShell "cd .."
; PowerShell "cd .."
; PowerShell "cd dev"
; PowerShell "cd radix"
; PowerShell "code .\NexisDevelopmentProfessional\"
; "


; Windows Snapping
; ^+o::Send {LWin Down} {Shift Down} {Up} {Shift Down} {LWin Up}
; ^+j::Send {LWin Down} {Shift Down} {Left} {Shift Up} {LWin Up}
; ^+h::Send {LWin Down} {Left} {LWin Up} {esc}
; ^+j::Send {LWin Down} {Left} {LWin Up}  {esc}          
; ^+k::Send {LWin Down} {Right} {LWin Up} {esc}
; ^+l::Send {LWin Down} {Right} {LWin Up} {esc}
; ^+m::Send {LWin Down} {Down} {Down} {LWin Up}



; Windows Terminal Scrolling


; Alt-Tab
; LControl & LShift::AltTab
; RControl & Enter::ShiftAltTab

; ; Control Tab to switch apps
; ; Remap Ctrl-Tab to Alt-Tab  --> works but requires enter to go
; ^Tab::
; Send {Alt down}{Tab}
; return

; GOOD ONES TO REMAP =====================================================
;CapsLock & s::Send {Home}
;CapsLock & `;::Send {End}  ; the ` accent before ; is necessary to escape

; Other examples of combos taken from vim.fandom.com =====================
;CapsLock & b::Send ^b
;CapsLock & c::Send ^c
;CapsLock & d::Send ^d
;CapsLock & e::Send ^e
;CapsLock & f::Send ^f
;CapsLock & g::Send ^g
;CapsLock & h::Send ^h
;CapsLock & i::Send ^i
;CapsLock & j::Send ^j
;CapsLock & k::Send ^k
;CapsLock & l::Send ^l
;CapsLock & m::Send ^m
;CapsLock & n::Send ^n
;CapsLock & o::Send ^o
;CapsLock & p::Send ^p
;CapsLock & q::Send ^q
;CapsLock & r::Send ^r
;CapsLock & s::Send ^s
;CapsLock & t::Send ^t
;CapsLock & u::Send ^u
;CapsLock & v::Send ^v
;CapsLock & w::Send ^w
;CapsLock & x::Send ^x
;CapsLock & y::Send ^y
;CapsLock & z::Send ^z
;CapsLock & 0::Send ^0
;CapsLock & 1::Send ^1
;CapsLock & 2::Send ^2
;CapsLock & 3::Send ^3
;CapsLock & 4::Send ^4
;CapsLock & 5::Send ^5
;CapsLock & 6::Send ^6
;CapsLock & 7::Send ^7
;CapsLock & 8::Send ^8
;CapsLock & 9::Send ^9
; how to scape ` and ; ?
; CapsLock & `::Send ^`
; CapsLock & ; ::Send ^;
;CapsLock & '::Send ^'
;CapsLock & ,::Send ^,
;CapsLock & .::Send ^.
;CapsLock & /::Send ^/
;CapsLock & -::Send ^-
;CapsLock & =::Send ^=
;CapsLock & [::Send ^[
;CapsLock & ]::Send ^]

;keyword substitutions
::kss::keyboard shortcut for