-- AI ghost-text completion (like Copilot) through OpenRouter with Claude
-- Haiku. The key comes from $OPENROUTER_API_KEY (set in ~/.zshenv, which is
-- deliberately not in the dotfiles repo). Without it, nothing is sent.
--
-- Insert mode: <Tab> accepts the whole suggestion (blink.cmp keymap, falls
-- back to snippet jumps / a literal tab), <M-l> accepts one line, <M-w> one
-- word, <M-]>/<M-[> next/previous suggestion (or ask for one now), <M-e>
-- dismisses. <leader>at turns automatic suggestions off/on for the session,
-- e.g. before opening code that must not leave the machine.
--
-- Every pause in typing (debounce 400 ms, at most one request a second)
-- sends up to ~16k characters around the cursor to OpenRouter.
vim.g.ai_ghost_text = vim.g.ai_ghost_text ~= false

-- Buffers that are never auto-completed: prompts, explorers, pickers.
local ignore_ft = {
  "TelescopePrompt",
  "minifiles",
  "snacks_input",
  "snacks_terminal",
  "lazygit",
  "help",
  "qf",
  "dap-repl",
}

return {
  spec = { src = "https://github.com/milanglacier/minuet-ai.nvim" },
  config = function()
    require("minuet").setup({
      provider = "openai_compatible",
      provider_options = {
        openai_compatible = {
          name = "AI", -- shown by the lualine spinner while a request runs
          model = "~anthropic/claude-haiku-latest",
          end_point = "https://openrouter.ai/api/v1/chat/completions",
          api_key = "OPENROUTER_API_KEY",
          stream = true,
          optional = { max_tokens = 256 },
        },
      },
      -- One suggestion per request: cheaper and faster; <M-]> asks again.
      n_completions = 1,
      request_timeout = 3,
      notify = "error",
      virtualtext = {
        auto_trigger_ft = { "*" },
        auto_trigger_ignore_ft = ignore_ft,
        keymap = {
          accept_line = "<M-l>",
          accept_word = "<M-w>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<M-e>",
        },
        -- Hide while the blink.cmp menu is open (blink shows its own ghost
        -- text for the selected item).
        show_on_completion_menu = false,
      },
      enable_predicates = {
        function()
          return vim.g.ai_ghost_text
            and vim.bo.buftype == ""
            and vim.env.OPENROUTER_API_KEY ~= nil
            and vim.env.OPENROUTER_API_KEY ~= ""
            and vim.api.nvim_buf_line_count(0) < 20000
        end,
      },
    })

    vim.keymap.set("n", "<leader>at", function()
      vim.g.ai_ghost_text = not vim.g.ai_ghost_text
      if not vim.g.ai_ghost_text then
        require("minuet.virtualtext").action.dismiss()
      end
      vim.notify("AI ghost text " .. (vim.g.ai_ghost_text and "on" or "off"))
    end, { desc = "Toggle AI ghost text" })
  end,
}
