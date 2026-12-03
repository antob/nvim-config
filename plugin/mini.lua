require("mini.icons").setup()
-- oil, snacks and others fall back to the nvim-web-devicons API.
MiniIcons.mock_nvim_web_devicons()

require("mini.pairs").setup()

local clue = require("mini.clue")
clue.setup({
  triggers = {
    { mode = "n", keys = "<Leader>" },
    { mode = "x", keys = "<Leader>" },
    { mode = "n", keys = "g" },
    { mode = "x", keys = "g" },
    { mode = "n", keys = "[" },
    { mode = "n", keys = "]" },
    { mode = "n", keys = "z" },
    { mode = "x", keys = "z" },
    { mode = "n", keys = "<C-w>" },
    { mode = "n", keys = '"' },
    { mode = "x", keys = '"' },
    { mode = "i", keys = "<C-r>" },
    { mode = "c", keys = "<C-r>" },
    { mode = "n", keys = "'" },
    { mode = "n", keys = "`" },
  },
  clues = {
    { mode = "n", keys = "<Leader><Tab>", desc = "+tabs" },
    { mode = "n", keys = "<Leader>b", desc = "+buffer" },
    { mode = "n", keys = "<Leader>c", desc = "+code" },
    { mode = "n", keys = "<Leader>f", desc = "+file/find" },
    { mode = "n", keys = "<Leader>g", desc = "+git" },
    { mode = "n", keys = "<Leader>gh", desc = "+hunks" },
    { mode = "n", keys = "<Leader>j", desc = "+just" },
    { mode = "n", keys = "<Leader>q", desc = "+quit/session" },
    { mode = "n", keys = "<Leader>s", desc = "+search" },
    { mode = "n", keys = "<Leader>u", desc = "+ui" },
    { mode = "n", keys = "<Leader>w", desc = "+windows" },
    { mode = "n", keys = "<Leader>x", desc = "+diagnostics/quickfix" },
    clue.gen_clues.builtin_completion(),
    clue.gen_clues.g(),
    clue.gen_clues.marks(),
    clue.gen_clues.registers(),
    clue.gen_clues.windows(),
    clue.gen_clues.z(),
  },
  window = { delay = 300 },
})
