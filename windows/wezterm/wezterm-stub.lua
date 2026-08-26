-- Copy this to %USERPROFILE%\.wezterm.lua on a new Windows machine.
--
-- WezTerm runs as a Windows app, so it reads its config from the Windows home dir
-- rather than from WSL. This stub is the only thing that lives Windows-side: it
-- resolves the WSL distro, then hands off to the real config in the repo at
-- ~/.dotfiles/home/.config/wezterm/wezterm.lua so there's a single source of truth.
--
-- Caveat: WezTerm's config file watcher does not reliably fire across the \\wsl.localhost
-- share, so edits to the real config may not hot-reload. Press Ctrl+Shift+R to reload.

local wezterm = require("wezterm")

local WSL_USER = "urbanskr" -- matches home.username in home.nix

-- Discovered from the registry, so the distro name isn't hardcoded.
local domains = wezterm.default_wsl_domains()
local distribution = domains[1] and domains[1].distribution

if not distribution then
	wezterm.log_error("no WSL distro found; falling back to WezTerm defaults")
	return wezterm.config_builder()
end

local config_path = table.concat({
	"\\\\wsl.localhost",
	distribution,
	"home",
	WSL_USER,
	".dotfiles",
	"home",
	".config",
	"wezterm",
	"wezterm.lua",
}, "\\")

return dofile(config_path)
