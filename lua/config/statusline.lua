-- Recreates LazyVim's lualine (catppuccin theme, globalstatus, user tweaks: thin component
-- separators, no section separators, progress/location in place of the clock).
local M = {}

local root = require("util.root")

local SEP = " \u{20d2}"
local icons = {
  branch = "\u{e0a0}",
  -- Second space separates the (two cell wide) icon from the server names.
  lsp = "\u{f085}  ",
  root = "\u{f126d} ",
  readonly = " \u{f033e} ",
  added = "\u{f0fe} ",
  modified = "\u{f14b} ",
  removed = "\u{f146} ",
}

-- lualine's mode names and theme colors.
local mode_names = {
  n = "NORMAL",
  no = "O-PENDING",
  nov = "O-PENDING",
  noV = "O-PENDING",
  ["no\22"] = "O-PENDING",
  niI = "NORMAL",
  niR = "NORMAL",
  niV = "NORMAL",
  nt = "NORMAL",
  ntT = "NORMAL",
  v = "VISUAL",
  vs = "VISUAL",
  V = "V-LINE",
  Vs = "V-LINE",
  ["\22"] = "V-BLOCK",
  ["\22s"] = "V-BLOCK",
  s = "SELECT",
  S = "S-LINE",
  ["\19"] = "S-BLOCK",
  i = "INSERT",
  ic = "INSERT",
  ix = "INSERT",
  R = "REPLACE",
  Rc = "REPLACE",
  Rx = "REPLACE",
  Rv = "V-REPLACE",
  Rvc = "V-REPLACE",
  Rvx = "V-REPLACE",
  c = "COMMAND",
  cv = "EX",
  ce = "EX",
  r = "REPLACE",
  rm = "MORE",
  ["r?"] = "CONFIRM",
  ["!"] = "SHELL",
  t = "TERMINAL",
}
local mode_colors = {
  VISUAL = "visual",
  ["V-LINE"] = "visual",
  ["V-BLOCK"] = "visual",
  SELECT = "visual",
  ["S-LINE"] = "visual",
  ["S-BLOCK"] = "visual",
  REPLACE = "replace",
  ["V-REPLACE"] = "replace",
  INSERT = "insert",
  COMMAND = "command",
  EX = "command",
  MORE = "command",
  CONFIRM = "command",
  TERMINAL = "terminal",
}

local c_bg ---@type string|integer
local derived = {} ---@type table<string, string>

local function setup_highlights()
  derived = {}
  local ok, palettes = pcall(require, "catppuccin.palettes")
  if not ok then
    return
  end
  local C = palettes.get_palette()
  c_bg = C.base
  local theme = {
    normal = { C.blue, C.mantle },
    insert = { C.green, C.base },
    terminal = { C.green, C.base },
    command = { C.peach, C.base },
    visual = { C.mauve, C.base },
    replace = { C.red, C.base },
  }
  for name, colors in pairs(theme) do
    vim.api.nvim_set_hl(0, "StlA_" .. name, { bg = colors[1], fg = colors[2], bold = true })
    vim.api.nvim_set_hl(0, "StlB_" .. name, { bg = C.surface0, fg = colors[1] })
  end
  vim.api.nvim_set_hl(0, "StlC", { bg = c_bg, fg = C.text })
  vim.api.nvim_set_hl(0, "MsgArea", { bg = C.base, fg = C.text })
end

-- A group with the fg (and bold) of `src` on the section c background.
local function hl(src, extra)
  local key = src .. (extra and "_bold" or "")
  if not derived[key] then
    local name = "StlC_" .. key:gsub("[^%w_]", "_")
    local def = vim.api.nvim_get_hl(0, { name = src, link = false })
    vim.api.nvim_set_hl(0, name, { fg = def.fg, bg = c_bg, bold = extra or def.bold })
    derived[key] = name
  end
  return "%#" .. derived[key] .. "#"
end

local function escape(s)
  return (s:gsub("%%", "%%%%"))
end

local function root_dir()
  local cwd, dir = assert(vim.uv.cwd()), root.get()
  if dir == cwd then
    return ""
  end
  return hl("Special") .. icons.root .. escape(vim.fs.basename(dir))
end

local function diagnostics(buf)
  local counts = vim.diagnostic.count(buf)
  local signs = (vim.diagnostic.config().signs or {}).text or {}
  local out = {}
  for _, sev in ipairs({ "ERROR", "WARN", "INFO", "HINT" }) do
    local n = counts[vim.diagnostic.severity[sev]]
    if n and n > 0 then
      local group = "Diagnostic" .. sev:sub(1, 1) .. sev:sub(2):lower()
      out[#out + 1] = hl(group) .. (signs[vim.diagnostic.severity[sev]] or sev:sub(1, 1)) .. n
    end
  end
  return table.concat(out, " ")
end

local function filetype_icon(buf)
  local ft = vim.bo[buf].filetype
  if ft == "" or not _G.MiniIcons then
    return ""
  end
  local icon, group = MiniIcons.get("filetype", ft)
  return hl(group) .. icon
end

-- LazyVim's pretty_path; full path when the window is at least 160 columns wide.
local function pretty_path(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    return ""
  end
  local cwd, dir = assert(vim.uv.cwd()), root.get(buf)
  if path:find(cwd, 1, true) == 1 then
    path = path:sub(#cwd + 2)
  elseif path:find(dir, 1, true) == 1 then
    path = path:sub(#dir + 2)
  end
  local parts = vim.split(path, "/", { plain = true })
  if vim.o.columns < 160 and #parts > 3 then
    parts = { parts[1], "…", unpack(parts, #parts - 1) }
  end
  local name = escape(table.remove(parts))
  local modified = vim.bo[buf].modified
  local out = hl("StlC")
  if #parts > 0 then
    out = out .. escape(table.concat(parts, "/")) .. "/"
  end
  out = out .. (modified and hl("MatchParen") or hl("StlC", true)) .. name
  if vim.bo[buf].readonly then
    out = out .. hl("MatchParen") .. icons.readonly
  end
  return out
end

-- Attached language servers (Copilot included). A pending or failing Copilot shows its name
-- in the warning/error color (status from `didChangeStatus`, plugin/copilot.lua).
local function lsp_clients(buf)
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    local name = escape(client.name)
    local status = client.name == "copilot" and vim.g.copilot_status
    if status and not vim.lsp.inline_completion.is_enabled() then
      status = "pending"
    end
    if status == "pending" or status == "error" then
      name = hl(status == "error" and "DiagnosticError" or "DiagnosticWarn") .. name .. hl("Special")
    end
    names[#names + 1] = name
  end
  if #names == 0 then
    return ""
  end
  return hl("Special") .. icons.lsp .. table.concat(names, ", ")
end

local function diff(buf)
  local d = vim.b[buf].gitsigns_status_dict
  if not d then
    return ""
  end
  local out = {}
  for _, item in ipairs({
    { d.added, icons.added, "GitSignsAdd" },
    { d.changed, icons.modified, "GitSignsChange" },
    { d.removed, icons.removed, "GitSignsDelete" },
  }) do
    if item[1] and item[1] > 0 then
      out[#out + 1] = hl(item[3]) .. item[2] .. item[1]
    end
  end
  return table.concat(out, " ")
end

local function progress()
  local cur, total = vim.fn.line("."), vim.fn.line("$")
  if cur == 1 then
    return "Top"
  elseif cur == total then
    return "Bot"
  end
  return ("%2d%%%%"):format(math.floor(cur / total * 100))
end

-- Pads components and joins them with the thin separator, like a lualine section.
local function section(components)
  local out = {}
  for _, c in ipairs(components) do
    if c ~= "" then
      out[#out + 1] = c
    end
  end
  if #out == 0 then
    return ""
  end
  -- lualine pads each component with a space on both sides and puts the separator between.
  return hl("StlC") .. " " .. table.concat(out, hl("StlC") .. " " .. SEP .. " ") .. hl("StlC") .. " "
end

function M.render()
  local buf = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local mode = mode_names[vim.api.nvim_get_mode().mode] or "NORMAL"
  local color = mode_colors[mode] or "normal"
  local head = vim.b[buf].gitsigns_head

  local a = ("%%#StlA_%s# %s "):format(color, mode)
  local b = head and head ~= "" and ("%%#StlB_%s# %s %s "):format(color, icons.branch, escape(head)) or ""

  local icon = filetype_icon(buf)
  local path = pretty_path(buf)
  local c = section({
    root_dir(),
    diagnostics(buf),
    icon ~= "" and path ~= "" and (icon .. " " .. path) or icon .. path,
  })

  local lsp_progress = vim.ui.progress_status()
  local x = section({
    lsp_progress ~= "" and (hl("StlC") .. escape(lsp_progress)) or "",
    lsp_clients(buf),
    diff(buf),
  })

  local z = ("%%#StlA_%s# %s %%3l:%%-2v "):format(color, progress())

  return a .. b .. c .. "%#StlC#%=" .. x .. z
end

setup_highlights()
vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

local group = vim.api.nvim_create_augroup("user_statusline", { clear = true })
-- Rebuild the statusline highlight groups after a colorscheme change.
vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = setup_highlights })
-- Redraw the statusline when mode, diagnostics or LSP state changes.
vim.api.nvim_create_autocmd(
  { "ModeChanged", "DiagnosticChanged", "Progress", "LspProgress", "LspAttach", "LspDetach" },
  {
    group = group,
    -- Deferred: a synchronous redraw during a prompt buffer's ModeChanged resets its cursor.
    callback = vim.schedule_wrap(function()
      vim.cmd.redrawstatus()
    end),
  }
)

return M
