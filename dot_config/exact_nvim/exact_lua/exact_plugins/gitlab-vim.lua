-- Official GitLab plugin: GitLab Duo Code Suggestions via the GitLab
-- Language Server (gitlab-lsp, installed into the plugin with npm).
--
-- Code Suggestions only start in buffers whose git repository has a remote on
-- the company GitLab host (lua/config/gitlab.lua), so code from other
-- projects is never sent to the company's GitLab Duo. Suggestions show up in the blink.cmp
-- menu like any other LSP completion.
--
-- Commands: :GitLabCodeSuggestionsStart/Stop, :GitLabMRReview, :Glab,
-- :checkhealth gitlab. MR keymaps (gl…) are in lua/config/gitlab.lua.
-- Review buffer: c comment, dc delete draft, ]f/[f files, ]c/[c hunks,
-- gS publish drafts (:Submit), :Approve, q close.
local gl = require("config.gitlab")

-- `npm ci` (not `npm install`, which the plugin's own install command runs):
-- it does not rewrite package-lock.json, so :PackUpdate's git checkout is
-- never blocked by local changes.
local function build(path, on_done)
  vim.notify("gitlab.vim: installing the GitLab Language Server (npm ci) …")
  vim.system({ "npm", "ci", "--omit=dev", "--no-audit", "--no-fund" }, { cwd = path, text = true }, function(res)
    vim.schedule(function()
      if res.code == 0 then
        vim.notify("gitlab.vim: GitLab Language Server installed")
        if on_done then
          on_done()
        end
      else
        vim.notify("gitlab.vim: npm ci failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      end
    end)
  end)
end

local function lsp_installed(path)
  return vim.uv.fs_stat(path .. "/node_modules/@gitlab-org/gitlab-lsp/package.json") ~= nil
end

local filetypes = { "c", "cpp", "go", "python", "sh", "lua", "cmake", "javascript", "typescript", "rust", "markdown" }

local function start_in(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return
  end
  if not vim.tbl_contains(filetypes, vim.bo[buf].filetype) or not gl.is_gitlab_repo(buf) then
    return
  end
  gl.token_async(function(token)
    if not token then
      return -- silent here; explicit commands show the hint
    end
    -- gitlab.vim only reads the token from $GITLAB_TOKEN (or prompts each
    -- session). It is set only once a buffer of a company repo is opened.
    vim.env.GITLAB_TOKEN = token
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("silent! GitLabCodeSuggestionsStart")
      end)
    end
  end)
end

return {
  spec = { src = "https://gitlab.com/gitlab-org/editor-extensions/gitlab.vim" },
  build = function(path)
    if gl.enabled then
      build(path)
    end
  end,
  config = function()
    if not gl.enabled then
      return -- no gitlab_host in lua/config/local.lua: GitLab integration off
    end
    require("gitlab").setup({
      gitlab_url = gl.url,
      statusline = { enabled = false }, -- lualine shows the LSP state instead
      -- :GitLabMRReview buffer. Submit on gS instead of the default
      -- <leader>s, which would shadow the whole <leader>s search group there.
      mr_review = {
        enabled = true,
        keymaps = { submit = "gS" },
      },
      code_suggestions = {
        -- The plugin's own FileType autostart (all projects) stays off;
        -- start_in() below starts it for company repos only.
        enabled = false,
        auto_filetypes = filetypes,
        ghost_text = { enabled = false }, -- blink.cmp shows the suggestions
      },
      language_server = {
        workspace_settings = {
          codeCompletion = { enableSecretRedaction = true },
          telemetry = { enabled = false },
        },
      },
    })

    local path = vim.pack.get({ "gitlab.vim" })[1].path
    local function start_all()
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) then
          start_in(buf)
        end
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("UserGitLabCodeSuggestions", { clear = true }),
      pattern = filetypes,
      callback = function(ev)
        if lsp_installed(path) then
          start_in(ev.buf)
        end
      end,
    })

    if not lsp_installed(path) and vim.fn.executable("npm") == 1 then
      build(path, start_all)
    end

    vim.keymap.set("n", "<leader>gS", function()
      local client = vim.lsp.get_clients({ name = "gitlab_code_suggestions", bufnr = 0 })[1]
      if client then
        vim.cmd("GitLabCodeSuggestionsStop")
        vim.notify("GitLab Duo Code Suggestions: off")
      elseif not gl.token() then
        gl.missing_token_hint()
      else
        vim.env.GITLAB_TOKEN = gl.token()
        vim.cmd("GitLabCodeSuggestionsStart")
      end
    end, { desc = "Toggle GitLab Duo Code Suggestions" })
  end,
}
