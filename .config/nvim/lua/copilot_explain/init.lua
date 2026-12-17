local function copilot_about_line(prompt_user, selection)
  local file = vim.fn.expand("%:p")
  if file == "" then
    vim.notify("Current buffer has no filename", vim.log.levels.ERROR)
    return
  end

  local line_number = vim.api.nvim_win_get_cursor(0)[1]
  local source_line = vim.api.nvim_get_current_line()
  local context = ("Line from %s:%d:\n%s"):format(file, line_number, source_line)
  if selection then
    local start_line = vim.fn.line("v")
    local end_line = line_number
    if start_line > end_line then
      start_line, end_line = end_line, start_line
    end
    local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
    context = ("Lines from %s:%d-%d:\n%s")
      :format(file, start_line, end_line, table.concat(lines, "\n"))
  end
  local cwd = vim.fn.getcwd()

  local function run(prompt)
    local line_specific_prompt = ("%s\n\n%s"):format(prompt, context)

    local output = vim.fn.system({
      "tmux",
      "split-window",
      "-h",
      "-c",
      cwd,
      "copilot -i " .. vim.fn.shellescape(line_specific_prompt),
    })

    if vim.v.shell_error ~= 0 then
      vim.notify("Could not start Copilot in tmux: " .. vim.fn.trim(output),
        vim.log.levels.ERROR)
    end
  end

  if prompt_user then
    vim.ui.input({ prompt = "Prompt: " }, function(prompt)
      if prompt and vim.trim(prompt) ~= "" then
        run(prompt)
      end
    end)
  else
    run(selection and "Explain these lines." or "Explain this line.")
  end
end

vim.keymap.set("n", "<leader>ce", function()
  copilot_about_line(false)
end, { desc = "Explain current line with Copilot" })

vim.keymap.set("n", "<leader>ca", function()
  copilot_about_line(true)
end, { desc = "Ask Copilot about current line" })

vim.keymap.set("x", "<leader>ce", function()
  copilot_about_line(false, true)
end, { desc = "Explain selected lines with Copilot" })

vim.keymap.set("x", "<leader>ca", function()
  copilot_about_line(true, true)
end, { desc = "Ask Copilot about selected lines" })
