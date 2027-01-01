-- Never query the terminal with OSC 52: support for writes does not imply
-- permission to read, and an unanswered query blocks paste for ten seconds.
local M = {}

local function proc_lines(pid, file)
  local ok, lines = pcall(vim.fn.readfile, "/proc/" .. pid .. "/" .. file)
  return ok and lines or {}
end

local function proc_ppid(pid)
  for _, line in ipairs(proc_lines(pid, "status")) do
    local ppid = line:match("^PPid:%s+(%d+)")
    if ppid then
      return tonumber(ppid)
    end
  end
end

local function ancestor_process_named(name)
  local pid = vim.fn.getpid()

  for _ = 1, 16 do
    local ppid = proc_ppid(pid)
    if not ppid or ppid <= 1 then
      return false
    end

    local comm = proc_lines(ppid, "comm")[1] or ""
    if comm:find(name, 1, true) then
      return true
    end

    pid = ppid
  end

  return false
end

local function run(cmd, lines)
  vim.fn.system(cmd, lines)
  return vim.v.shell_error == 0
end

local function is_empty(lines)
  return #lines == 0 or (#lines == 1 and lines[1] == "")
end

local function wayland_command(cmd, register)
  if register == "*" then
    cmd[#cmd + 1] = "--primary"
  end
  return cmd
end

local function tmux_sets_terminal_clipboard()
  local setting = vim.fn.systemlist({ "tmux", "show-options", "-sv", "set-clipboard" })
  return vim.v.shell_error == 0 and (setting[1] == "on" or setting[1] == "external")
end

local function tmux_mark_current_buffer_cleared()
  run({ "tmux", "set-option", "-sF", "@omarchy-nvim-cleared-buffer", "#{buffer_name}" })
end

local function tmux_load_buffer(lines)
  local cmd = { "tmux", "load-buffer" }
  if tmux_sets_terminal_clipboard() then
    cmd[#cmd + 1] = "-w"
  end
  cmd[#cmd + 1] = "-"
  return run(cmd, lines)
end

local function tmux_copy(lines)
  if is_empty(lines) then
    tmux_mark_current_buffer_cleared()
    return true
  end
  return tmux_load_buffer(lines)
end

local function tmux_current_buffer()
  local buffers = vim.fn.systemlist({ "tmux", "display-message", "-p",
    "#{buffer_name}\n#{@omarchy-nvim-cleared-buffer}" })
  if vim.v.shell_error ~= 0 then
    return { failed = true }
  end
  local current, cleared = buffers[1], buffers[2]
  if not current or current == "" or current == cleared then
    return { empty = true }
  end
  return { name = current }
end

function M.setup()
  local in_tmux = vim.env.TMUX ~= nil
  local in_ssh = vim.env.SSH_TTY ~= nil or vim.env.SSH_CONNECTION ~= nil
  local in_herdr = vim.env.HERDR_PANE_ID ~= nil or ancestor_process_named("herdr")

  if not (in_tmux or in_ssh or in_herdr) then
    return
  end

  local osc52 = require("vim.ui.clipboard.osc52")
  local has_wayland = vim.env.WAYLAND_DISPLAY ~= nil
    and vim.fn.executable("wl-copy") == 1
    and vim.fn.executable("wl-paste") == 1

  local has_tmux = in_tmux and vim.fn.executable("tmux") == 1
  local last_copy = {}

  local function terminal_copy_enabled()
    return vim.g.omarchy_remote_clipboard_osc52 ~= false
  end

  local function uses_tmux(register)
    return has_tmux and register == "+" and terminal_copy_enabled()
  end

  local function pastes_from_tmux(register)
    return uses_tmux(register) and (in_ssh or not has_wayland)
  end

  local function pasted_last_copy(register)
    return vim.deepcopy(last_copy[register] or { {}, "v" })
  end

  local function paste_from_command(register, cmd)
    local lines = vim.fn.systemlist(cmd, "", 1)
    if vim.v.shell_error ~= 0 then
      return pasted_last_copy(register)
    end
    if last_copy[register] and vim.deep_equal(lines, last_copy[register][1]) then
      return pasted_last_copy(register)
    end
    return lines
  end

  local function paste_from_tmux(register)
    local buffer = tmux_current_buffer()
    if buffer.failed then
      return pasted_last_copy(register)
    end
    if buffer.empty then
      return { {}, "v" }
    end
    return paste_from_command(register, { "tmux", "save-buffer", "-b", buffer.name, "-" })
  end

  local function copy(register)
    local terminal_copy = osc52.copy(register)

    return function(lines, regtype)
      last_copy[register] = { vim.deepcopy(lines), regtype }

      if has_wayland then
        run(wayland_command({ "wl-copy", "--sensitive", "--type", "text/plain" }, register), lines)
      end
      if uses_tmux(register) and tmux_copy(lines) then
        return
      end
      if terminal_copy_enabled() then
        terminal_copy(lines)
      end
    end
  end

  local function paste(register)
    return function()
      if pastes_from_tmux(register) then
        return paste_from_tmux(register)
      end
      if has_wayland then
        return paste_from_command(register, wayland_command({ "wl-paste", "--no-newline" }, register))
      end
      return pasted_last_copy(register)
    end
  end

  vim.g.clipboard = {
    name = "OmarchyRemoteClipboard",
    copy = { ["+"] = copy("+"), ["*"] = copy("*") },
    paste = { ["+"] = paste("+"), ["*"] = paste("*") },
    cache_enabled = 0,
  }

  if vim.g.omarchy_remote_clipboard_sync ~= false then
    vim.opt.clipboard:append("unnamedplus")
  end
end

return M
