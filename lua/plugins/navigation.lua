return {
  {
    "folke/snacks.nvim",
    priority = 900,
    opts = {
      notifier = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          projects = {
            dev = { "~/sourcegit" },
            patterns = { ".git" },
            recent = false,
            max_depth = 4,
            confirm = function(picker, item)
              picker:close()
              if not item then return end
              vim.fn.chdir(item.file)
              Snacks.picker.files({ hidden = true })
            end,
          },
        },
      },
    },
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-mini/mini.icons" },
    opts = {
      view_options = { show_hidden = true },
      skip_confirm_for_simple_edits = false,
    },
  },
}
