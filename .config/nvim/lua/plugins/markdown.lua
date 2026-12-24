-- lua/plugins/markdown.lua
-- Markdown 增强，替代 plasticboy/vim-markdown。
-- 语法高亮已由 Treesitter 接管，这里加上编辑器内的美观渲染。
--
-- obsidian.nvim 的 ui 已关（plugins/obsidian.lua），两边同时渲染会抢 conceallevel 和 extmark。
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Markdown 渲染开关" },
    },
    opts = {
      heading = { enabled = true },
      code = { enabled = true },
    },
  },
}
