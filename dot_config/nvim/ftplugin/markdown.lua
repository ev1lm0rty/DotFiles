-- Disable line numbers for Markdown files
vim.opt_local.number = false
vim.opt_local.relativenumber = false

-- Disable Spellcheck
vim.opt_local.spell = false

-- Disable completion engine (handles both blink.cmp & nvim-cmp)
vim.b.completion = false
vim.b.blink_cmp_enabled = false

local ok, cmp = pcall(require, "cmp")
if ok then
  cmp.setup.buffer({ enabled = false })
end
