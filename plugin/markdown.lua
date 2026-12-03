local render = require("render-markdown")

render.setup({
  code = { sign = false, width = "block", right_pad = 1 },
  heading = { sign = false, icons = {} },
  checkbox = { enabled = false },
  latex = { enabled = false },
})

Snacks.toggle({
  name = "Render Markdown",
  get = render.get,
  set = render.set,
}):map("<leader>um")
