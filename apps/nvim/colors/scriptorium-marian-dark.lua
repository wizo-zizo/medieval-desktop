-- Scriptorium Marian Dark
vim.cmd("highlight clear"); vim.o.background = "dark"; vim.o.termguicolors = true; vim.g.colors_name = "scriptorium-marian-dark"
local c = { page = "#11234f", tint = "#1b3369", field = "#0c1a3e", ink = "#ebe6d6", dim = "#a8b8dd", accent = "#d9b65e", on = "#11234f", rule = "#b0954f", thin = "#3f5fa6", strong = "#ccd8f0", select = "#2d57ab" }
local a = { "#1b3369", "#d97a82", "#8fb8a0", "#d9b65e", "#7fa6e0", "#b99ad0", "#82bccb", "#c9cfdd", "#7383a6", "#eb98a0", "#abd0b9", "#ecd08a", "#a4c2f0", "#d0b6e2", "#a4d3df", "#f5f1e4" }      -- a[1] is terminal colour 0
local function h(g, fg, bg, o) o = o or {}; o.fg = fg; o.bg = bg; vim.api.nvim_set_hl(0, g, o) end
for i = 1, 16 do vim.g["terminal_color_" .. (i - 1)] = a[i] end
h("Normal", c.ink, c.page); h("NormalFloat", c.ink, c.page); h("FloatBorder", c.rule, c.page); h("NormalNC", c.ink, c.page); h("SignColumn", c.dim, c.page); h("EndOfBuffer", c.thin)
h("CursorLine", nil, c.tint); h("CursorLineNr", c.accent, c.tint, { bold = true }); h("LineNr", c.dim); h("ColorColumn", nil, c.tint); h("Visual", nil, c.select); h("Cursor", c.page, c.accent)
h("Search", c.ink, c.select); h("IncSearch", c.on, c.accent); h("CurSearch", c.on, c.accent); h("MatchParen", c.accent, nil, { bold = true, underline = true })
h("StatusLine", c.ink, c.tint); h("StatusLineNC", c.dim, c.tint); h("WinSeparator", c.thin); h("TabLine", c.dim, c.tint); h("TabLineSel", c.accent, c.page, { bold = true }); h("TabLineFill", nil, c.tint)
h("Pmenu", c.ink, c.tint); h("PmenuSel", c.ink, c.select); h("PmenuSbar", nil, c.tint); h("PmenuThumb", nil, c.thin); h("Folded", c.dim, c.tint); h("NonText", c.thin); h("Whitespace", c.thin); h("Title", c.accent, nil, { bold = true }); h("Directory", a[5]); h("ErrorMsg", a[2]); h("WarningMsg", a[4]); h("MoreMsg", a[3]); h("Question", c.accent)
h("Comment", c.dim, nil, { italic = true }); h("Statement", c.accent); h("Keyword", c.accent); h("Conditional", c.accent); h("Repeat", c.accent); h("Operator", c.strong); h("PreProc", c.accent); h("Include", c.accent)
h("String", a[3]); h("Character", a[3]); h("Constant", a[6]); h("Number", a[6]); h("Boolean", a[6]); h("Function", a[5]); h("Identifier", c.ink); h("Type", a[4]); h("Special", a[7]); h("Delimiter", c.strong); h("Underlined", c.accent, nil, { underline = true }); h("Todo", c.on, c.accent, { bold = true }); h("Error", a[2])
h("DiagnosticError", a[2]); h("DiagnosticWarn", a[4]); h("DiagnosticInfo", a[5]); h("DiagnosticHint", a[7]); h("DiagnosticOk", a[3])
h("DiffAdd", a[3], c.tint); h("DiffChange", a[4], c.tint); h("DiffDelete", a[2], c.tint); h("DiffText", c.ink, c.select); h("Added", a[3]); h("Changed", a[4]); h("Removed", a[2]); h("GitSignsAdd", a[3]); h("GitSignsChange", a[4]); h("GitSignsDelete", a[2])
h("@variable", c.ink); h("@markup.heading", c.accent, nil, { bold = true }); h("@markup.link", c.accent, nil, { underline = true }); h("TelescopeBorder", c.rule); h("TelescopeSelection", c.ink, c.select); h("TelescopeMatching", c.accent)
