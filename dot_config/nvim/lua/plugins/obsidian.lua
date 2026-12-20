return {
  "epwalsh/obsidian.nvim",
  version = "*",
  lazy = true,
  ft = "markdown",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    workspaces = {
      { name = "notes", path = vim.fn.expand("~/Work/notes") },
    },

    templates = {
      folder = "_ASSETS/_Templates",
      date_format = "%d-%b-%Y",
      time_format = "%H%M",
      substitutions = {
        date = function()
          return os.date("%d-%b-%Y")
        end,
      },
    },

    note_id_func = function(title)
      local prefix = os.date("%Y%m%d%H%M")
      if title ~= nil then
        local slug = title:lower():gsub("%s+", "-"):gsub("[^a-z0-9-]", "")
        return prefix .. "-" .. slug
      end
      return prefix
    end,

    note_frontmatter_func = function(note)
      local out = { tags = note.tags, date = os.date("%Y-%m-%d") }
      if note.metadata and not vim.tbl_isempty(note.metadata) then
        for k, v in pairs(note.metadata) do
          out[k] = v
        end
      end
      return out
    end,

    new_notes_location = "root",

    mappings = {
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true },
      },
      ["<cr>"] = {
        action = function()
          return require("obsidian").util.smart_action()
        end,
        opts = { buffer = true, expr = true },
      },
    },

    follow_url_func = function(url)
      vim.fn.jobstart({ "open", url })
    end,

    ui = {
      enable = true,
      checkboxes = {
        [" "] = { char = "󰄱", hl_group = "ObsidianTodo" },
        ["x"] = { char = "", hl_group = "ObsidianDone" },
      },
    },
  },

  keys = {
    { "<leader>on", "<cmd>ObsidianNew<cr>", desc = "New note" },
    { "<leader>ot", "<cmd>ObsidianTemplate<cr>", desc = "Insert template" },
    { "<leader>os", "<cmd>ObsidianSearch<cr>", desc = "Search notes" },
    { "<leader>oq", "<cmd>ObsidianQuickSwitch<cr>", desc = "Quick switch" },
    { "<leader>ob", "<cmd>ObsidianBacklinks<cr>", desc = "Backlinks" },
    { "<leader>ol", "<cmd>ObsidianLinks<cr>", desc = "Links in note" },
    { "<leader>oo", "<cmd>ObsidianOpen<cr>", desc = "Open in Obsidian app" },
  },
}
