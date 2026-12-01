-- lua/plugins/lsp.lua
-- LSP：代码补全、跳转、诊断、重命名，替代原来的 YouCompleteMe + jedi-vim。
-- Mason 负责自动下载语言服务器，nvim-lspconfig 提供默认配置。
return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "mason-org/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- 诊断显示样式
      vim.diagnostic.config({
        virtual_text = true,
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
      })

      -- 让 LSP 补全能力对齐 nvim-cmp
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("*", { capabilities = capabilities })

      -- 附加到 buffer 时绑定按键
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_attach_keymaps", { clear = true }),
        callback = function(ev)
          local function m(keys, fn, desc)
            vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = "LSP: " .. desc })
          end
          m("gd", vim.lsp.buf.definition, "跳转到定义")
          m("gD", vim.lsp.buf.declaration, "跳转到声明")
          m("gr", "<cmd>Telescope lsp_references<cr>", "查找引用")
          m("gi", vim.lsp.buf.implementation, "跳转到实现")
          m("K", vim.lsp.buf.hover, "查看文档")
          m("<leader>rn", vim.lsp.buf.rename, "重命名符号")
          m("<leader>ca", vim.lsp.buf.code_action, "代码动作")
          m("<leader>fm", function() vim.lsp.buf.format({ async = true }) end, "格式化")
        end,
      })

      -- lua_ls 识别 vim 全局变量，避免 "undefined global vim" 警告
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })

      -- markdown-oxide：Obsidian 风格的 markdown LSP（[[双链]] 补全、反链、悬停预览、断链诊断、日记）。
      -- 默认配置来自 nvim-lspconfig 的 lsp/markdown_oxide.lua（cmd / filetypes / :LspToday 等命令），
      -- 这里用函数调用形式做合并，不要写成 vim.lsp.config.markdown_oxide = {...}，那样会整个覆盖掉默认值。
      vim.lsp.config("markdown_oxide", {
        -- 官方要求开启：新建未解析的笔记、外部改动文件后，服务器才能及时重新索引。
        capabilities = {
          workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
        },
        -- 先找 .obsidian / .moxide.toml，找不到再退回 .git。默认是三者平级取最近的那个，
        -- 而 ~/Sync/wiki 里嵌着 Blog/、vault/ 等 git 仓库，会把根目录错认成子仓库，索引不到整个 vault。
        root_markers = { { ".obsidian", ".moxide.toml" }, ".git" },
      })

      -- obsidian.nvim 会在 workspaces 里的笔记上另起一个 obsidian-ls，补全、跳转、引用、重命名、
      -- 大纲这几项和 markdown-oxide 重复：[[ 补全会出两份候选，gd/gr 会弹列表而不是直接跳。
      -- 两个都挂上的 buffer 里，这几项交给 obsidian-ls（config/obsidian_completion.lua 的补全调优、
      -- gf 跟随双链都建立在它上面）；markdown-oxide 只补它没有的：K 悬停预览、断链诊断、
      -- 「创建未解析笔记」代码动作、:LspToday 日记命令。
      -- 不在 obsidian.nvim workspaces 里的 markdown（dotfiles、博客仓库、其它 vault）由 markdown-oxide 全权负责。
      -- 两个 LSP 谁先挂上不固定，所以每次有 client 挂上都检查一遍。改的是 client 级能力，
      -- 但 markdown-oxide 按 vault 根目录起实例，同一个实例下的笔记都属于同一个 workspace，影响范围一致。
      local oxide_overlap = {
        "completionProvider",
        "definitionProvider",
        "referencesProvider",
        "renameProvider",
        "documentSymbolProvider",
        "workspaceSymbolProvider",
      }
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("markdown_oxide_defer_to_obsidian", { clear = true }),
        callback = function(ev)
          local oxide = vim.lsp.get_clients({ bufnr = ev.buf, name = "markdown_oxide" })[1]
          local obsidian = vim.lsp.get_clients({ bufnr = ev.buf, name = "obsidian-ls" })[1]
          if oxide and obsidian then
            for _, cap in ipairs(oxide_overlap) do
              oxide.server_capabilities[cap] = nil
            end
          end
        end,
      })

      -- 自动安装并启用这些服务器 (按需增删)
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "pyright", "ts_ls", "bashls", "jsonls", "yamlls", "markdown_oxide" },
        -- Mason 里装过的服务器默认全部启用。marksman 的功能 markdown-oxide 都有，
        -- 两个一起开 markdown 补全/跳转会重复，所以排除（包还留在 Mason 里，删掉这行即恢复）。
        automatic_enable = { exclude = { "marksman" } },
      })
    end,
  },
}
