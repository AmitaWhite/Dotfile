-- 열어 둔 파일 이름을 두 곳에 그린다. 위쪽 버퍼라인(bufferline.nvim) 대신이다.
--   상태줄: 열어 둔 버퍼 전체. 지금 파일만 또렷하게 (plugins/lualine.lua 가 buffers() 를 부른다)
--           탭이 둘 이상이면 오른쪽에 탭 번호 (tabs)
--   winbar: 창을 나눴을 때만, 창마다 맨 윗줄에 그 창의 파일 이름 (setup_winbar)
-- 이름이 같은 파일이 여럿이면 구별될 때까지 앞에 폴더를 붙인다. 저장 안 했으면 ●, 읽기 전용이면 [readonly]
-- 색(LualineText, LualineDim)은 plugins/lualine.lua 에서 정한다
local M = {}

local WINBAR = "%{%v:lua.require'util.filebar'.winbar()%}"

local function is_file(buf)
  return vim.bo[buf].buftype == ""
end

-- 버퍼 번호 순서. Shift+H/L(:bprevious, :bnext)이 도는 순서와 같다
local function file_buffers()
  return vim.tbl_filter(function(buf)
    return vim.bo[buf].buflisted and is_file(buf)
  end, vim.api.nvim_list_bufs())
end

-- 버퍼 번호 → 화면에 쓸 이름
local function labels(bufs)
  local parts, depth, out = {}, {}, {}
  for _, buf in ipairs(bufs) do
    local name = vim.api.nvim_buf_get_name(buf)
    parts[buf] = name == "" and { "[No Name]" } or vim.split(name, "/", { plain = true, trimempty = true })
    depth[buf] = 1
  end
  local again = true
  while again do
    again = false
    local same = {}
    for _, buf in ipairs(bufs) do
      local p = parts[buf]
      out[buf] = table.concat(p, "/", #p - depth[buf] + 1)
      same[out[buf]] = same[out[buf]] or {}
      table.insert(same[out[buf]], buf)
    end
    for _, group in pairs(same) do
      for _, buf in ipairs(#group > 1 and group or {}) do
        if depth[buf] < #parts[buf] then
          depth[buf] = depth[buf] + 1
          again = true
        end
      end
    end
  end
  for _, buf in ipairs(bufs) do
    local bo = vim.bo[buf]
    out[buf] = out[buf]
      .. (bo.modified and " ●" or "")
      .. ((bo.readonly or not bo.modifiable) and " [readonly]" or "")
  end
  return out
end

local function paint(group, text)
  return "%#" .. group .. "#" .. text:gsub("%%", "%%%%")
end

local last_file -- 탐색기, 검색창에 있을 때도 마지막으로 보던 파일을 또렷하게 둔다

-- 상태줄에 넣을 버퍼 목록. 화면 폭 max 칸을 넘으면 지금 파일 주변만 남기고 … 로 줄인다
function M.buffers(max)
  local bufs = file_buffers()
  if #bufs == 0 then
    return ""
  end
  local cur = vim.api.nvim_get_current_buf()
  if vim.tbl_contains(bufs, cur) then
    last_file = cur
  end
  local names = labels(bufs)
  local at = 1
  for i, buf in ipairs(bufs) do
    if buf == last_file then
      at = i
    end
  end

  local function width(i)
    return vim.fn.strdisplaywidth(names[bufs[i]]) + 2
  end
  local first, last, used = at, at, width(at)
  local grew = true
  while grew do
    grew = false
    if last < #bufs and used + width(last + 1) <= max then
      last, used, grew = last + 1, used + width(last + 1), true
    end
    if first > 1 and used + width(first - 1) <= max then
      first, used, grew = first - 1, used + width(first - 1), true
    end
  end

  local out = {}
  if first > 1 then
    table.insert(out, paint("LualineDim", "…"))
  end
  for i = first, last do
    table.insert(out, paint(bufs[i] == last_file and "LualineText" or "LualineDim", names[bufs[i]]))
  end
  if last < #bufs then
    table.insert(out, paint("LualineDim", "…"))
  end
  return table.concat(out, "  ")
end

-- 탭(창 배치 한 벌) 번호. 탭이 둘 이상일 때만, 지금 탭을 또렷하게
function M.tabs()
  local tabs = vim.api.nvim_list_tabpages()
  if #tabs < 2 then
    return ""
  end
  local cur, out = vim.api.nvim_get_current_tabpage(), {}
  for i, tab in ipairs(tabs) do
    table.insert(out, paint(tab == cur and "LualineText" or "LualineDim", tostring(i)))
  end
  return table.concat(out, " ")
end

-- 창 하나의 winbar. 그리는 동안 nvim 이 그 창을 현재 창으로 잠깐 바꾸고, 진짜 현재 창은 g:actual_curwin 에 있다
function M.winbar()
  local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
  local bufs = file_buffers()
  if not vim.tbl_contains(bufs, buf) then
    table.insert(bufs, buf)
  end
  local active = tonumber(vim.g.actual_curwin) == win
  return " " .. paint(active and "LualineText" or "LualineDim", labels(bufs)[buf])
end

local function update_winbars()
  local files, others = {}, {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local floating = vim.api.nvim_win_get_config(win).relative ~= ""
    table.insert((not floating and is_file(vim.api.nvim_win_get_buf(win))) and files or others, win)
  end
  local function set(win, value)
    local now = vim.wo[win].winbar
    -- 다른 플러그인(dap-ui 등)이 쓰는 winbar 는 건드리지 않는다
    if now ~= value and (now == "" or now == WINBAR) then
      vim.api.nvim_set_option_value("winbar", value, { scope = "local", win = win })
    end
  end
  for _, win in ipairs(files) do
    set(win, #files > 1 and WINBAR or "")
  end
  -- 나눌 때 옵션이 복사되므로 도움말, 탐색기 창에 딸려 온 것은 지운다
  for _, win in ipairs(others) do
    set(win, "")
  end
end

function M.setup_winbar()
  vim.api.nvim_create_autocmd({ "WinNew", "WinClosed", "WinEnter", "BufWinEnter", "TabEnter", "TermOpen" }, {
    group = vim.api.nvim_create_augroup("my_winbar", { clear = true }),
    desc = "창을 나눴을 때만 창 위에 파일 이름",
    -- WinClosed 는 창이 사라지기 직전, WinNew 는 버퍼가 정해지기 전에 불려서 한 박자 늦춘다
    callback = vim.schedule_wrap(update_winbars),
  })
  update_winbars()
end

return M
