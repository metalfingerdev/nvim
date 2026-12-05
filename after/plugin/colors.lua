-- tokyonight, recoloured by the theme's palette when there is one (nixos-dotfiles' `theme` keeps
-- ~/.local/state/theme/nvim.lua, rewritten on every switch); tokyonight's own colours without it.
local dir = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/theme"

local function apply()
    local ok, p = pcall(dofile, dir .. "/nvim.lua")
    if not ok or type(p) ~= "table" then p = nil end
    vim.o.background = (p and not p.dark) and "light" or "dark"
    require("tokyonight").setup({
        cache = false, -- on_colors changes with the file: never serve the last compile
        on_colors = p and function(c)
            c.bg, c.bg_dark, c.bg_dark1, c.bg_highlight, c.bg_visual = p.surface, p.container, p.container, p.high, p.highest
            c.bg_float, c.bg_popup, c.bg_sidebar, c.bg_statusline = p.container, p.container, p.container, p.container
            c.fg, c.fg_dark, c.fg_float, c.fg_sidebar = p.text, p.dim, p.text, p.dim
            c.fg_gutter, c.dark3, c.dark5, c.comment, c.border = p.outline, p.outline, p.dim, p.dim, p.outline
            c.blue, c.blue0, c.blue1, c.blue2, c.blue5, c.blue6, c.blue7 = p.primary, p.secondary, p.primary, p.primary, p.primary, p.primary, p.secondary
            c.red, c.red1, c.green, c.green1, c.green2, c.yellow, c.orange = p.bad, p.bad, p.good, p.good, p.good, p.warn, p.warn
            c.magenta, c.magenta2, c.purple = p.ansi[6], p.ansi[6], p.ansi[6]
            c.cyan, c.teal, c.terminal_black = p.ansi[7], p.ansi[7], p.ansi[1]
        end or nil,
    })
    vim.cmd.colorscheme("tokyonight")
    vim.cmd("hi Directory guibg=NONE")
    vim.cmd("hi SignColumn guibg=NONE")
    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
    vim.api.nvim_set_hl(0, "LineNr", { bg = "none" })
end
apply()

-- Live: the folder, not the file, since a switch replaces nvim.lua rather than editing it.
local watch = vim.uv.new_fs_event()
if watch then
    watch:start(dir, {}, vim.schedule_wrap(function(_, name)
        if name == "nvim.lua" then apply() end
    end))
end
