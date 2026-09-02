-- ~/.config/wezterm/wezterm.lua — live-symlinked from ~/.dotfiles/home/.config/wezterm
-- Edit this file directly — no home-manager rebuild needed. On WSL2, WezTerm's file
-- watcher doesn't fire across the \\wsl.localhost share, so press Ctrl+Shift+R to reload.
--
-- Cross-platform by design (see CLAUDE.md conventions): on Windows/WSL2 this file is
-- loaded by the *Windows* WezTerm via windows/wezterm/wezterm-stub.lua (copied to
-- %USERPROFILE%\.wezterm.lua), and it opens straight into the WSL distro running zsh.
-- On macOS it's loaded directly.

local wezterm = require("wezterm")

local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil
local is_macos = wezterm.target_triple:find("darwin") ~= nil

-- ── Appearance ───────────────────────────────────────────────────────────────
config.color_scheme = "rose-pine-moon" -- built in; no plugin needed
-- CaskaydiaCove = Nerd Fonts' patched Cascadia Code, so ligatures (!= -> =>) are on.
-- Caveat: only CaskaydiaCoveNerdFont-Regular.ttf is installed, so WezTerm synthesizes
-- bold and italic from it. If faux-italic looks bad once LazyVim lands, install the full
-- family (CascadiaCode.zip from the ryanoasis/nerd-fonts release) — no config change needed.
-- Hack Nerd Font is fully installed and is the fallback for anything Cove lacks.
config.font = wezterm.font_with_fallback({ "CaskaydiaCove Nerd Font", "Hack Nerd Font" })
-- Retina packs more pixels per point than a typical Windows display.
config.font_size = is_macos and 15.0 or 12.0
config.window_background_opacity = 0.80
config.audible_bell = "Disabled" -- belt and suspenders alongside zsh's own `unsetopt beep`
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = "RESIZE"

if is_macos then
	config.macos_window_background_blur = 50
end

-- Background image. Windows-only: this is a Windows-native absolute path, and OneDrive
-- syncs to a different location on macOS. Long-bracket string so the backslashes and
-- spaces need no escaping.
if is_windows then
	config.window_background_image =
		[[C:\Users\urbanskr\OneDrive - Reed Elsevier Group ICO Reed Elsevier Inc\ryan\moon.jpg]]
	-- Knock the photo right back so text stays legible — a full-brightness photo behind
	-- a terminal is unreadable. brightness is the knob to tune (0.0 = black, 1.0 = as-is;
	-- try 0.15–0.2 if you want the moon more visible). hue/saturation at 1.0 = unchanged.
	config.window_background_image_hsb = { brightness = 0.1, saturation = 1.0, hue = 1.0 }
end

-- ── Shell ────────────────────────────────────────────────────────────────────
-- On Windows, default into WSL running zsh, which lives in the nix profile — so `chsh`
-- stays unnecessary. Domains are auto-discovered from the registry, so no distro name
-- is hardcoded here.
if is_windows then
	local wsl_domains = wezterm.default_wsl_domains()
	for _, domain in ipairs(wsl_domains) do
		-- Not `{ "zsh", "-l" }`: WSL execs this through a *non-login* `bash -c`, where
		-- /etc/profile.d/nix.sh hasn't run yet. A bare `zsh` isn't on PATH there and the
		-- pane dies immediately with `zsh: command not found` (127). Going through a
		-- login bash first picks up the nix profile; `exec` then replaces it with zsh so
		-- no stray bash lingers in the process tree. Beats hardcoding
		-- ~/.nix-profile/bin/zsh, which would break if the profile path ever moves.
		domain.default_prog = { "bash", "-lc", "exec zsh -l" }
	end
	config.wsl_domains = wsl_domains

	if wsl_domains[1] then
		config.default_domain = wsl_domains[1].name
	end
end

-- ── Dim unfocused windows so the focused one is obvious at a glance ──────────
local UNFOCUSED_FOREGROUND_TEXT_HSB = { hue = 1.0, saturation = 0.25, brightness = 0.45 }
local UNFOCUSED_WINDOW_BACKGROUND_OPACITY = 0.72

-- get_config_overrides() hands back a copy, so the current value is never the
-- same table we last stored; compare the fields instead of the identity.
local function same_text_hsb(actual, expected)
	if actual == nil or expected == nil then
		return actual == expected
	end
	return actual.hue == expected.hue
		and actual.saturation == expected.saturation
		and actual.brightness == expected.brightness
end

wezterm.on("window-focus-changed", function(window)
	local overrides = window:get_config_overrides() or {}
	local text_hsb, opacity
	if not window:is_focused() then
		text_hsb = UNFOCUSED_FOREGROUND_TEXT_HSB
		opacity = UNFOCUSED_WINDOW_BACKGROUND_OPACITY
	end

	-- Only write when one of the two values we own actually changes; a redundant
	-- set_config_overrides() call would trigger another config reload.
	if same_text_hsb(overrides.foreground_text_hsb, text_hsb) and overrides.window_background_opacity == opacity then
		return
	end

	overrides.foreground_text_hsb = text_hsb
	overrides.window_background_opacity = opacity
	window:set_config_overrides(overrides)
end)

return config
