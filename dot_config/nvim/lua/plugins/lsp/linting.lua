local utils = require("core.utils")
local is_enabled = utils.is_enabled("nvim_lint")

-- Binary of an nvim-lint linter, nil when it can't be told without running it.
local function linter_bin(lint, name)
  local linter = lint.linters[name]
  if type(linter) == "function" then
    linter = linter()
  end
  local cmd = type(linter) == "table" and linter.cmd
  if type(cmd) == "function" then
    local ok, result = pcall(cmd)
    cmd = ok and result or nil
  end
  return type(cmd) == "string" and cmd or nil
end

-- Linters not from mason only when on PATH, nvim-lint errors on missing ones.
local function available_linters(lint)
  local result = {}
  for ft, names in pairs(utils.linters_by_ft()) do
    local list = vim.tbl_filter(function(name)
      if utils.linters_from_mason(ft) then
        return true
      end
      local bin = linter_bin(lint, name)
      return not bin or utils.on_path(bin, utils.is_base(ft))
    end, names)
    result[ft] = #list > 0 and list or nil
  end
  return result
end

-- nvim-lint: https://github.com/mfussenegger/nvim-lint
return {
  "mfussenegger/nvim-lint",
  opts = {},
  enabled = is_enabled,
  config = function()
    local lint = require("lint")
    lint.linters_by_ft = available_linters(lint)
    vim.g.lint_on_save = utils.option("nvim_lint", "lint_on_save", true)

    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      callback = function()
        if vim.g.lint_on_save then
          -- runs the linters defined in 'linters_by_ft' for the current filetype
          lint.try_lint()
        end
      end,
    })

    vim.api.nvim_create_user_command("Lint", function()
      lint.try_lint()
    end, { desc = "Lint current buffer" })

    vim.api.nvim_create_user_command("LintToggle", function()
      vim.g.lint_on_save = not vim.g.lint_on_save
      if not vim.g.lint_on_save then
        for _, names in pairs(lint.linters_by_ft) do
          for _, name in ipairs(names) do
            vim.diagnostic.reset(lint.get_namespace(name))
          end
        end
      end
      vim.notify("Lint on save " .. (vim.g.lint_on_save and "on" or "off"))
    end, { desc = "Toggle lint on save" })
  end,
}
