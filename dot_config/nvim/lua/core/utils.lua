local M = {}
local plugins = require("config.plugins")

function M.is_enabled(name)
  local plugin = plugins[name]
  if plugin == nil then
    return true
  end
  return plugin.enabled ~= false
end

-- Value of 'key' for 'name' in config/plugins.lua, 'default' if unset.
function M.option(name, key, default)
  local plugin = plugins[name]
  if plugin == nil or plugin[key] == nil then
    return default
  end
  return plugin[key]
end

-- Buffer setting wins over the global one (see :FormatToggle).
function M.autoformat_enabled(bufnr)
  local enabled = vim.b[bufnr or 0].autoformat
  if enabled == nil then
    enabled = vim.g.autoformat
  end
  return enabled == true
end

local by_ft = require("config.tools").by_ft

-- Base languages from config/machine.lua: they get their treesitter parsers
-- and mason packages. Aliases like cpp share the table of their language.
local function base_tools_by_ft()
  local ok, machine = pcall(require, "config.machine")
  local languages = ok and machine.languages or {}

  local base = {}
  for _, language in ipairs(languages) do
    if by_ft[language] then
      base[by_ft[language]] = true
    else
      vim.notify("Unknown language in config/machine.lua: " .. language, vim.log.levels.WARN)
    end
  end

  local result = {}
  for ft, cfg in pairs(by_ft) do
    if base[cfg] then
      result[ft] = cfg
    end
  end
  return result
end

local base_by_ft = base_tools_by_ft()

-- Mason installs the tools of a base language with install = "mason".
local function from_mason(cfg)
  return M.is_enabled("mason") and cfg.install == "mason"
end

local mason_bin = vim.fs.normalize(vim.fn.stdpath("data") .. "/mason/bin")

-- 'bin' is on PATH. Only base languages may use mason's bin directory,
-- otherwise leftovers of a removed language would still start.
function M.on_path(bin, allow_mason)
  if allow_mason then
    return vim.fn.executable(bin) == 1
  end
  for _, dir in ipairs(vim.split(vim.env.PATH or "", ":", { plain = true })) do
    if dir ~= "" and vim.fs.normalize(dir) ~= mason_bin and vim.fn.executable(dir .. "/" .. bin) == 1 then
      return true
    end
  end
  return false
end

-- Appends 'value' to 'result' the first time it is seen, tracked via 'seen'.
local function add_unique(result, seen, value)
  if not seen[value] then
    seen[value] = true
    table.insert(result, value)
  end
end

-- Unique 'lsp' values across 'tools', optionally restricted by 'filter(cfg)'.
local function collect_lsp_servers(tools, filter)
  local seen, result = {}, {}
  for _, cfg in pairs(tools) do
    if cfg.lsp and (not filter or filter(cfg)) then
      for _, server in ipairs(cfg.lsp) do
        add_unique(result, seen, server)
      end
    end
  end
  return result
end

-- Maps filetype -> list from by_ft[ft][field] (e.g. 'linters'/'formatters').
local function collect_by_ft(field)
  local result = {}
  for ft, cfg in pairs(by_ft) do
    local list = cfg[field]
    if list and #list > 0 then
      result[ft] = list
    end
  end
  return result
end

-- Servers mason installs, enabled without a PATH check.
function M.mason_lsp_servers()
  return collect_lsp_servers(base_by_ft, from_mason)
end

-- Servers of base languages, they may use mason's bin directory.
function M.base_lsp_servers()
  return collect_lsp_servers(base_by_ft)
end

-- Servers of every language, the rest is enabled when on PATH.
function M.lsp_servers()
  return collect_lsp_servers(by_ft)
end

function M.linters_by_ft()
  return collect_by_ft("linters")
end

-- Linters of 'ft' come from mason, no PATH check (they may still install).
function M.linters_from_mason(ft)
  return base_by_ft[ft] ~= nil and from_mason(base_by_ft[ft])
end

function M.is_base(ft)
  return base_by_ft[ft] ~= nil
end

-- conform checks for the formatters itself and reports missing ones on format.
function M.formatters_by_ft()
  return collect_by_ft("formatters")
end

function M.mason_tools()
  local seen, result = {}, {}
  for _, cfg in pairs(base_by_ft) do
    if from_mason(cfg) then
      for _, list in ipairs({ cfg.formatters or {}, cfg.linters or {}, cfg.tools or {} }) do
        for _, tool in ipairs(list) do
          add_unique(result, seen, M.mason_pkg_aliases[tool] or tool)
        end
      end
    end
  end
  return result
end

-- Unique treesitter parsers: base parsers plus those of the base languages.
function M.treesitter_parsers()
  local seen, result = {}, {}
  for _, parser in ipairs(require("config.tools").base_parsers) do
    add_unique(result, seen, parser)
  end
  for _, cfg in pairs(base_by_ft) do
    for _, parser in ipairs(cfg.parsers or {}) do
      add_unique(result, seen, parser)
    end
  end
  return result
end

-- Mason Aliases
M.mason_pkg_aliases = {
  ruff_format = "ruff",
}

return M
