local M = {}

local english_input = "com.apple.keylayout.ABC"
local backend = nil
local saved_insert_input = nil
local normal_input_forced = false

local function trim(value)
  return vim.trim(value or "")
end

local function detect_backend()
  if backend ~= nil then
    return backend
  end

  if vim.fn.executable("macism") == 1 then
    backend = "macism"
    return backend
  end

  if vim.fn.executable("im-select") == 1 then
    backend = "im-select"
    return backend
  end

  backend = false
  return backend
end

local function run_command(args)
  local result = vim.system(args, { text = true }):wait()
  if result.code ~= 0 then
    return nil
  end

  return trim(result.stdout)
end

local function current_input()
  local active_backend = detect_backend()
  if not active_backend then
    return nil
  end

  return run_command({ active_backend })
end

local function switch_input(input_source)
  local active_backend = detect_backend()
  if not active_backend or not input_source or input_source == "" then
    return false
  end

  return run_command({ active_backend, input_source }) ~= nil
end

local function force_normal_input()
  local current = current_input()
  if not current then
    return
  end

  if current ~= english_input then
    saved_insert_input = current
    if switch_input(english_input) then
      normal_input_forced = true
    end
    return
  end

  normal_input_forced = false
end

local function restore_insert_input()
  if not normal_input_forced then
    return
  end

  normal_input_forced = false

  if not saved_insert_input or saved_insert_input == english_input then
    return
  end

  switch_input(saved_insert_input)
end

function M.setup()
  if not detect_backend() then
    return
  end

  local group = vim.api.nvim_create_augroup("dotfiles_input_method", { clear = true })

  vim.api.nvim_create_autocmd("InsertLeave", {
    group = group,
    callback = force_normal_input,
  })

  vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    callback = restore_insert_input,
  })

  vim.api.nvim_create_autocmd("CmdlineEnter", {
    group = group,
    callback = force_normal_input,
  })
end

return M
