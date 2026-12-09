-- Shared GitLab settings for gitlab.vim (Duo Code Suggestions), gitlab.nvim
-- (merge requests) and the GitLab Duo CLI.
--
-- Host: `gitlab_host` from lua/config/local.lua, which chezmoi generates
-- from local data (~/.config/chezmoi/chezmoi.toml, asked once by
-- .chezmoi.toml.tmpl) so the company hostname is not in the public dotfiles
-- repo. Without a host, all GitLab integration stays off (M.enabled).
--
-- Token: $GITLAB_TOKEN if set, otherwise the token glab stores for the host
-- (`glab auth login --hostname <host>`). Nothing is stored in this config.
local M = {}

local ok, local_cfg = pcall(require, "config.local")
M.host = ok and type(local_cfg) == "table" and local_cfg.gitlab_host or ""
M.enabled = M.host ~= ""
M.url = M.enabled and ("https://" .. M.host) or nil

local function env_token()
  local t = vim.env.GITLAB_TOKEN
  return t and t ~= "" and t or nil
end

local function glab_cmd()
  return { "glab", "config", "get", "token", "--host", M.host }
end

local cached ---@type string|false|nil  false = looked up, none found

--- Token, blocking (glab takes ~0.3 s; call only on explicit actions).
---@return string|nil
function M.token()
  local t = env_token()
  if t then
    return t
  end
  if cached == nil then
    cached = false
    if vim.fn.executable("glab") == 1 then
      local res = vim.system(glab_cmd(), { text = true }):wait(5000)
      local out = res.code == 0 and vim.trim(res.stdout or "") or ""
      cached = out ~= "" and out or false
    end
  end
  return cached or nil
end

--- Token, asynchronously. `cb` runs on the main loop with the token or nil.
---@param cb fun(token: string|nil)
function M.token_async(cb)
  local t = env_token()
  if t or cached ~= nil then
    return cb(t or cached or nil)
  end
  if vim.fn.executable("glab") == 0 then
    cached = false
    return cb(nil)
  end
  vim.system(glab_cmd(), { text = true }, function(res)
    local out = res.code == 0 and vim.trim(res.stdout or "") or ""
    vim.schedule(function()
      if cached == nil then
        cached = out ~= "" and out or false
      end
      cb(cached or nil)
    end)
  end)
end

function M.missing_token_hint()
  vim.notify(
    ("GitLab: no token for %s. Run `glab auth login --hostname %s` (or set $GITLAB_TOKEN, scope: api)."):format(
      M.host,
      M.host
    ),
    vim.log.levels.WARN
  )
end

-- git root -> boolean: does a remote of this repo point at M.host?
local remote_cache = {}

--- True when the buffer's git repository has a remote on M.host.
---@param buf integer
function M.is_gitlab_repo(buf)
  if not M.enabled then
    return false
  end
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" then
    return false
  end
  local root = vim.fs.root(name, ".git")
  if not root then
    return false
  end
  if remote_cache[root] == nil then
    local res = vim.system({ "git", "-C", root, "remote", "-v" }, { text = true }):wait(2000)
    remote_cache[root] = res.code == 0 and (res.stdout or ""):find(M.host, 1, true) ~= nil
  end
  return remote_cache[root]
end

--- GitLab Duo CLI (agentic Duo Chat) in a floating terminal. `glab duo cli`
--- runs `duo`, or offers to install it the first time. GITLAB_HOST points it
--- at M.host; the token comes from glab (credential helper).
function M.duo()
  Snacks.terminal({ "glab", "duo", "cli" }, {
    cwd = require("config.util").root(),
    env = { GITLAB_HOST = M.url },
    win = { position = "float", title = " GitLab Duo " },
  })
end

-- Merge requests ----------------------------------------------------------
-- Reviewing happens in gitlab.vim (:GitLabMRReview: diff, draft comments,
-- :Submit, :Approve). Listing, creating, merging and pipelines use glab,
-- which picks the GitLab host from the repository's git remote.

local function repo_root()
  return require("config.util").git_root()
end

--- Run glab asynchronously in the repo; `cb(stdout)` on success.
local function glab(args, cb)
  local cmd = vim.list_extend({ "glab" }, args)
  vim.system(cmd, { cwd = repo_root(), text = true }, function(res)
    vim.schedule(function()
      if res.code ~= 0 then
        local msg = vim.trim((res.stderr ~= "" and res.stderr or res.stdout) or "")
        vim.notify("glab " .. table.concat(args, " ") .. ":\n" .. msg, vim.log.levels.ERROR)
        return
      end
      cb(res.stdout or "")
    end)
  end)
end

--- Pick an open MR (optionally filtered, e.g. { "--reviewer=@me" }) and
--- open it in gitlab.vim's review buffer.
function M.mr_pick(filter)
  local args = vim.list_extend({ "mr", "list", "--output", "json", "--per-page", "100" }, filter or {})
  glab(args, function(out)
    local ok, mrs = pcall(vim.json.decode, out)
    if not ok or type(mrs) ~= "table" or #mrs == 0 then
      vim.notify("GitLab: no open merge requests")
      return
    end
    vim.ui.select(mrs, {
      prompt = "Merge request",
      format_item = function(mr)
        local author = mr.author and mr.author.username or "?"
        return ("!%d  %s  (%s, %s)"):format(mr.iid, mr.title, author, mr.source_branch or "")
      end,
    }, function(mr)
      if mr then
        vim.cmd("GitLabMRReview " .. mr.iid)
      end
    end)
  end)
end

--- Review the MR of the current branch.
function M.mr_review_current()
  glab({ "mr", "view", "--output", "json" }, function(out)
    local ok, mr = pcall(vim.json.decode, out)
    if ok and type(mr) == "table" and mr.iid then
      vim.cmd("GitLabMRReview " .. mr.iid)
    else
      vim.notify("GitLab: no merge request for the current branch", vim.log.levels.WARN)
    end
  end)
end

--- Interactive glab command in a floating terminal.
local function glab_term(args, title)
  return function()
    Snacks.terminal(vim.list_extend({ "glab" }, args), {
      cwd = repo_root(),
      win = { position = "float", title = " " .. title .. " " },
      interactive = true,
      -- Keep the window after glab exits so errors stay readable (q closes).
      auto_close = false,
    })
  end
end

function M.setup()
  if not M.enabled or vim.fn.executable("glab") == 0 then
    return
  end
  local map = vim.keymap.set
  map("n", "<leader>ag", M.duo, { desc = "GitLab Duo (CLI)" })

  -- gl…: GitLab merge requests (group label in lua/plugins/which-key.lua).
  map("n", "glm", function()
    M.mr_pick()
  end, { desc = "Review MR (pick)" })
  map("n", "glR", function()
    M.mr_pick({ "--reviewer=@me" })
  end, { desc = "Review MR (assigned to me)" })
  map("n", "glr", M.mr_review_current, { desc = "Review MR of current branch" })
  map("n", "glo", function()
    glab({ "mr", "view", "--web" }, function() end)
  end, { desc = "Open MR in browser" })
  map("n", "glA", function()
    glab({ "mr", "approve" }, function()
      vim.notify("GitLab: merge request approved")
    end)
  end, { desc = "Approve MR of current branch" })
  map("n", "glc", glab_term({ "mr", "create", "--fill", "--web" }, "Create MR"), { desc = "Create MR (browser)" })
  map("n", "glC", glab_term({ "mr", "create" }, "Create MR"), { desc = "Create MR (interactive)" })
  map("n", "glM", glab_term({ "mr", "merge" }, "Merge MR"), { desc = "Merge MR of current branch" })
  map("n", "glp", glab_term({ "ci", "view" }, "Pipeline"), { desc = "Pipeline of current branch" })
  map("n", "glP", glab_term({ "ci", "list" }, "Pipelines"), { desc = "Pipelines (list)" })
end

return M
