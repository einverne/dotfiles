-- lua/plugins/markdown.lua
-- markview.nvim：在 buffer 里直接渲染 markdown（标题、列表、表格、代码块、callout、checkbox）。
-- 开 hybrid 模式：光标所在的语法节点（整张表、整个列表、整个代码块）还原成原文方便编辑，
-- 其余部分照常渲染。
--
-- obsidian.nvim 的 ui 已关（plugins/obsidian.lua），两边同时渲染会抢 conceallevel 和 extmark。
return {
  {
    "OXY2DEV/markview.nvim",
    -- 插件自己会按 filetype 延迟启动；官方明确说不要再交给 lazy.nvim 懒加载，否则首屏预览更慢。
    -- 高亮组取自当前主题，sonokai 的 priority = 1000 保证它先加载。
    lazy = false,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>um", "<cmd>Markview toggle<cr>", desc = "Markdown 渲染开关" },
    },
    opts = {
      preview = {
        icon_provider = "devicons",
        -- 插入模式也渲染。不加 "i" 的话一进插入模式整篇都退回原文，画面会整体跳一下。
        modes = { "n", "no", "c", "i" },
        -- 在这些模式下启用 hybrid：只有光标下的节点显示原文。
        -- 想改成只还原光标所在那一行，用 :Markview linewiseToggle 试试。
        hybrid_modes = { "n", "i" },
      },
    },
  },
}
