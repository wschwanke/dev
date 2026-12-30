
---@param lines string[]
---@return string[]
local function format_ini(lines)
  local out = {}
  local prev = "start"

  local function push(kind, text)
    out[#out + 1] = text
    prev = kind
  end

  for _, raw in ipairs(lines) do
    local line = raw:gsub("%s+$", "")
    local trimmed = line:gsub("^%s+", "")

    if trimmed == "" then
      if prev ~= "start" and prev ~= "blank" then
        push("blank", "")
      end
    elseif trimmed:match("^[;#]") then
      push("comment", trimmed)
    elseif trimmed:match("^%[.-%]") then
      local name = trimmed:match("^%[%s*(.-)%s*%]")
      local rest = trimmed:match("^%[.-%](.*)$")
      if prev ~= "start" and prev ~= "blank" then
        push("blank", "")
      end
      push("section", "[" .. name .. "]" .. rest)
    else
      local key, delim, value = trimmed:match("^([^=:%s][^=:]-)%s*([=:])%s*(.*)$")
      if key then
        if value == "" then
          push("kv", key .. " " .. delim)
        else
          push("kv", key .. " " .. delim .. " " .. value)
        end
      elseif line:match("^%s") and (prev == "kv" or prev == "cont") then
        push("cont", "    " .. trimmed)
      else
        push("other", line)
      end
    end
  end

  if out[#out] == "" then
    out[#out] = nil
  end

  return out
end

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        dosini = { "ini_fmt" },
      },
      formatters = {
        ini_fmt = {
          format = function(_, _, lines, callback)
            callback(nil, format_ini(lines))
          end,
        },
      },
    },
  },
}
