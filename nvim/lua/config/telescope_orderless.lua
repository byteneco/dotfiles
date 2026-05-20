local finders = require("telescope.finders")
local make_entry = require("telescope.make_entry")
local pickers = require("telescope.pickers")
local sorters = require("telescope.sorters")
local utils = require("telescope.utils")
local conf = require("telescope.config").values
local builtin = require("telescope.builtin")

local M = {}

local function split_terms(prompt)
  local terms = {}

  for term in string.gmatch(prompt or "", "%S+") do
    table.insert(terms, term)
  end

  return terms
end

local function escape_pcre(term)
  return term:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?%{%}%|\\])", "\\%1")
end

local function build_pcre_pattern(prompt)
  local terms = split_terms(prompt)
  if #terms == 0 then
    return nil
  end

  local pattern = {}
  for _, term in ipairs(terms) do
    pattern[#pattern + 1] = "(?=.*" .. escape_pcre(term) .. ")"
  end

  pattern[#pattern + 1] = ".*"
  return table.concat(pattern)
end

local function orderless_sorter()
  return sorters.Sorter:new({
    discard = true,
    scoring_function = function(_, prompt, line)
      local terms = split_terms(prompt)
      if #terms == 0 then
        return 1
      end

      local haystack = line:lower()
      local score = 0

      for _, term in ipairs(terms) do
        local start_col = haystack:find(term:lower(), 1, true)
        if not start_col then
          return -1
        end
        score = score + start_col
      end

      return score
    end,
    highlighter = function(_, prompt, display)
      local terms = split_terms(prompt)
      if #terms == 0 then
        return {}
      end

      local highlights = {}
      local display_lower = display:lower()

      for _, term in ipairs(terms) do
        local search_from = 1
        local term_lower = term:lower()

        while true do
          local start_col, end_col = display_lower:find(term_lower, search_from, true)
          if not start_col then
            break
          end

          highlights[#highlights + 1] = {
            start = start_col,
            finish = end_col,
          }

          search_from = end_col + 1
        end
      end

      return highlights
    end,
  })
end

function M.find_files()
  builtin.find_files({
    sorter = orderless_sorter(),
  })
end

function M.live_grep()
  local vimgrep_arguments = vim.deepcopy(conf.vimgrep_arguments)
  table.insert(vimgrep_arguments, "--pcre2")

  local live_grepper = finders.new_job(function(prompt)
    local pattern = build_pcre_pattern(prompt)
    if not pattern then
      return nil
    end

    return vim.tbl_flatten({
      vimgrep_arguments,
      "--",
      pattern,
    })
  end, make_entry.gen_from_vimgrep({}), nil, vim.uv.cwd())

  pickers
    .new({}, {
      prompt_title = "Live Grep",
      finder = live_grepper,
      previewer = conf.grep_previewer({}),
      sorter = sorters.highlighter_only({}),
      push_cursor_on_edit = true,
    })
    :find()
end

return M
