-- Ported from the LazyVim config, trimmed to plugins that are still installed.
local function palette(C)
  local U = require("catppuccin.utils.colors")
  return {
    state = { error = C.red, warning = C.yellow, info = C.sky, hint = C.teal },
    float = { bg = C.base, borderBg = C.base, borderFg = C.blue },
    separator = { bg = C.base, fg = C.base },
    U = U,
  }
end

local function overrides(C)
  local p = palette(C)
  local U, state, float = p.U, p.state, p.float

  local hl = {
    -- oil.nvim
    OilMtime = { fg = "#8383A9" },
    OilSize = { fg = "#87FF87" },
    OilRead = { fg = C.mauve },
    OilWrite = { fg = "#FD86D5" },
    OilExecute = { fg = C.teal },
    OilHyphen = { fg = C.red },

    -- snacks.nvim
    SnacksIndentScope = { fg = "#6C7087" },
    SnacksIndentChunk = { link = "SnacksIndent" },
    SnacksIndentBlank = { link = "SnacksIndent" },
    SnacksNormal = { link = "Normal" },
    SnacksNormalNC = { link = "Normal" },
    SnacksPickerMatch = { fg = C.blue, bg = U.darken(C.blue, 0.095, C.base) },
    SnacksTermFloatBorder = { bg = float.borderBg, fg = float.borderBg },
    SnacksPickerFloatBorder = { fg = float.borderBg, bg = float.borderBg },

    -- blink.cmp
    BlinkCmpSource = { fg = C.subtext0 },
    BlinkCmpLabel = { fg = C.text },
    BlinkCmpLabelDeprecated = { fg = C.surface1 },
    BlinkCmpLabelDescription = { fg = C.overlay0 },
    BlinkCmpLabelDetail = { fg = C.overlay0 },
    BlinkCmpLabelMatch = { fg = C.blue, bold = true },
    BlinkCmpMenuBorder = { bg = float.borderBg, fg = float.borderFg },
    BlinkCmpDoc = { bg = float.bg },
    BlinkCmpDocBorder = { bg = float.borderBg, fg = float.borderFg },
    BlinkCmpDocSeparator = { bg = float.borderBg, fg = C.teal },
    BlinkCmpSignatureHelp = { bg = float.bg },
    BlinkCmpSignatureHelpBorder = { bg = float.borderBg, fg = float.borderFg },

    -- popup menu
    PmenuSel = { bg = U.darken(C.blue, 0.64, C.base) },
    Pmenu = { bg = float.bg },
    PmenuThumb = { bg = float.borderFg },
    PmenuSbar = { bg = "NONE" },

    -- syntax
    ["@variable"] = { link = "Variable" },
    Todo = { fg = C.blue, bg = C.base },
    Error = { fg = C.red, bg = "NONE" },

    -- spelling
    SpellBad = { sp = state.error, undercurl = true },
    SpellCap = { sp = state.warning, undercurl = true },
    SpellLocal = { sp = state.info, undercurl = true },
    SpellRare = { sp = state.hint, undercurl = true },

    -- diagnostics
    ErrorMsg = { fg = state.error },
    DiagnosticUnderlineError = { undercurl = true, sp = state.error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = state.warning },
    DiagnosticUnderlineInfo = { undercurl = true, sp = state.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = state.hint },
    DiagnosticError = { fg = state.error },
    DiagnosticWarn = { fg = state.warning },
    DiagnosticInfo = { fg = state.info },
    DiagnosticHint = { fg = state.hint },
    DiagnosticUnnecessary = { fg = U.darken(C.text, 0.667, C.base), undercurl = true },
    DiagnosticFloatingError = { fg = state.error },
    DiagnosticFloatingWarn = { fg = state.warning },
    DiagnosticFloatingInfo = { fg = state.info },
    DiagnosticFloatingHint = { fg = state.hint },
    DiagnosticVirtualTextError = { fg = state.error, bg = "NONE" },
    DiagnosticVirtualTextHint = { fg = state.hint, bg = "NONE" },
    DiagnosticVirtualTextInfo = { fg = state.info, bg = "NONE" },
    DiagnosticVirtualTextWarn = { fg = state.warning, bg = "NONE" },

    -- floats
    FloatTitle = { bg = float.bg, fg = float.borderFg },
    NormalFloat = { bg = float.bg },
    FloatBorder = { bg = float.borderBg, fg = float.borderFg },

    -- separators
    WinSeparator = p.separator,
    VertSplit = p.separator,

    -- quicker.nvim (quickfix window)
    QuickFixBar = { fg = C.surface0, bg = C.base },
    QuickFixLineNr = { fg = C.overlay1, bg = C.base },

    LspInlayHint = { fg = C.surface1, bg = U.darken(C.surface1, 0.095, C.base) },
    ModeMsg = { fg = C.peach },
    FoldColumn = { bg = C.base },
    Folded = { bg = "NONE" },
    SnippetTabstop = { bg = U.darken(C.surface1, 0.7, C.base) },
    LspReferenceText = { bg = U.darken(C.surface1, 0.7, C.base), underline = false },
    LspReferenceRead = { link = "LspReferenceText" },
    LspReferenceWrite = { link = "LspReferenceText" },

    -- Keywords of the comment grammar (TODO, NOTE, HACK, FIXME ...): tinted background with
    -- the matching foreground instead of catppuccin's pastel block.
    ["@comment.todo"] = { fg = C.flamingo, bg = U.darken(C.flamingo, 0.25, C.base), bold = true, italic = false },
    ["@comment.note"] = { fg = C.blue, bg = U.darken(C.blue, 0.25, C.base), bold = true, italic = false },
    ["@comment.warning"] = { fg = C.yellow, bg = U.darken(C.yellow, 0.25, C.base), bold = true, italic = false },
    ["@comment.error"] = { fg = C.red, bg = U.darken(C.red, 0.25, C.base), bold = true, italic = false },
  }
  -- markview.nvim code blocks: the default mantle disappears on the transparent background
  local code_bg = p.U.darken(C.surface0, 0.5, C.mantle)
  hl.MarkviewCode = { bg = code_bg }
  hl.MarkviewCodeInfo = { bg = code_bg, fg = C.overlay1 }
  -- markview.nvim headings: catppuccin's rainbow colors without the background block
  local rainbow = { C.red, C.peach, C.yellow, C.green, C.sapphire, C.lavender }
  for i, fg in ipairs(rainbow) do
    hl["MarkviewPalette" .. i] = { fg = fg, bg = "NONE" }
  end
  return hl
end

return {
  latte = overrides,
  frappe = overrides,
  macchiato = overrides,
  mocha = overrides,
}
