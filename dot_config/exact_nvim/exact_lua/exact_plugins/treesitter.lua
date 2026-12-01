return {
  spec = {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    version = "main",
  },
  config = function()
    local parsers = {
      "bash",
      "c",
      "cmake",
      "cpp",
      "css",
      "dockerfile",
      "fish",
      "git_config",
      "go",
      "gomod",
      "gowork",
      "html",
      "hyprlang",
      "javascript",
      "json",
      "json5",
      "kitty",
      "lua",
      "luadoc",
      "markdown",
      "markdown_inline",
      "python",
      "qmljs",
      "query",
      "rasi",
      "regex",
      "toml",
      "tsx",
      "typescript",
      "vim",
      "vimdoc",
      "yaml",
      "zig",
    }

    local ts = require("nvim-treesitter")
    ts.setup({})
    ts.install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
      callback = function(ev)
        -- FileType events provide the filetype in `match`, not `filetype`.
        local ft = ev.match or ev.filetype
        if not ft or ft == "" then
          return
        end
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang then
          return
        end
        local ok_add, loaded = pcall(vim.treesitter.language.add, lang)
        if not ok_add or not loaded then
          return
        end
        pcall(vim.treesitter.start, ev.buf, lang)

        -- Filetype plugins run after this autocmd and may reset indentexpr.
        -- Set it on the next tick so treesitter indentation wins.
        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(ev.buf) then
            return
          end
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end)
      end,
    })
  end,
}
