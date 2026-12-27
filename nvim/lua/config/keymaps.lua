-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--
-- LazyVim 기본 키맵과 겹치지 않는 개인 키맵만 둔다 (REFACTOR.md Phase 0 규칙)
-- 창 분할 <leader>- <leader>| / 탭 <leader><tab>* / 검색 하이라이트 해제 <Esc> 는 LazyVim 기본 사용

local keymap = vim.keymap

-- jk 로 insert 모드 탈출
keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

-- 터미널: bottom 은 LazyVim 기본 <C-/> · <leader>ft. 아래 둘은 snacks.terminal 추가 레이아웃.
-- 인스턴스는 cmd + cwd + env + count 로 식별되므로 count 를 다르게 줘서 서로 독립시킨다.

-- 오른쪽 세로 터미널
keymap.set("n", "<leader>fh", function()
  Snacks.terminal(nil, {
    count = 5,
    win = {
      position = "right",
      width = 0.4,
    },
  })
end, { desc = "Terminal (Right Vertical)" })

-- 플로팅 터미널 토글 (toggleterm 대체, D2). 터미널 모드 안에서도 같은 키로 닫힌다.
keymap.set({ "n", "t" }, "<C-\\>", function()
  Snacks.terminal.toggle(nil, {
    count = 9,
    win = {
      position = "float",
      border = "rounded",
      width = 0.85,
      height = 0.85,
    },
  })
end, { desc = "Terminal (Float)" })

-- 지금 버퍼를 옆 분할 창으로 옮긴다. Zed 의 workspace::MoveItemToPaneInDirection 과 같은 키
-- (맥 Ctrl+Cmd+hjkl, 리눅스 Ctrl+Super+hjkl — nvim 은 Cmd/Super 를 D 로 쓴다).
-- 그쪽에 창이 없으면 새로 나눈다. 옮긴 뒤 커서도 따라간다.
-- 원래 창은 그 창에서 직전에 보던 버퍼(#)로 돌아가고, 그런 버퍼가 없으면 닫는다 (Zed 에서 빈 창이 닫히듯).
-- 창 사이 포커스 이동은 LazyVim 기본 Ctrl+hjkl 그대로.
-- ghostty 가 kitty 키보드 방식으로 Super 를 실어 보내야 하고, 리눅스는 niri 가 이 키를 먼저 잡으면 안 된다
local function move_buffer(dir)
  local src = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  local alt = vim.fn.bufnr("#")

  local target = vim.fn.win_getid(vim.fn.winnr(dir))
  if target == src then
    local split = { h = "leftabove vsplit", l = "rightbelow vsplit", k = "leftabove split", j = "rightbelow split" }
    vim.cmd(split[dir])
    target = vim.api.nvim_get_current_win()
  end
  vim.api.nvim_win_set_buf(target, buf)

  if alt > 0 and alt ~= buf and vim.fn.buflisted(alt) == 1 then
    vim.api.nvim_win_set_buf(src, alt)
  elseif #vim.api.nvim_tabpage_list_wins(0) > 1 then
    vim.api.nvim_win_close(src, false)
  end
  vim.api.nvim_set_current_win(target)
end

for key, name in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
  keymap.set("n", "<C-D-" .. key .. ">", function()
    move_buffer(key)
  end, { desc = "Move Buffer to " .. name .. " Split" })
end

-- 지금 창을 잠깐 화면 가득 크게 보고, 한 번 더 누르면 원래 분할로 돌아온다. Zed 의 ctrl-w f (workspace::ToggleZoom) 와 같은 키.
-- LazyVim 기본 <leader>wm · <leader>uZ 와 같은 동작이다.
-- nvim 기본 <C-w>f (커서 아래 파일을 새 분할로 열기)는 덮어쓴다. 필요하면 <C-w><C-f> 는 그대로 남아 있다
Snacks.toggle.zoom():map("<C-w>f")

-- 지금 창과 그 버퍼를 같이 닫는다. Zed 의 ctrl-w q 처럼 닫은 파일이 위 버퍼 줄에 남지 않는다.
-- - 같은 버퍼가 다른 창에도 있으면 창만 닫는다
-- - 파일 창이 하나뿐이면 버퍼만 닫고 창은 둔다 (nvim 을 끝내지 않는다. 끝내기는 <leader>qq)
-- - 저장 안 한 버퍼면 Snacks.bufdelete 가 묻고, 취소하면 창도 그대로 둔다
-- 버퍼는 두고 창만 닫기는 <leader>wd · <C-w>c, 창은 두고 버퍼만 닫기는 <leader>bd (LazyVim 기본)
keymap.set("n", "<C-w>q", function()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  -- 탐색기, 터미널, 도움말, 떠 있는 창은 nvim 기본대로 창만 닫는다
  if vim.bo[buf].buftype ~= "" or vim.api.nvim_win_get_config(win).relative ~= "" then
    vim.cmd("quit")
    return
  end
  if #vim.fn.win_findbuf(buf) > 1 then
    vim.api.nvim_win_close(win, false)
    return
  end

  local file_wins = vim.tbl_filter(function(w)
    return vim.api.nvim_win_get_config(w).relative == "" and vim.bo[vim.api.nvim_win_get_buf(w)].buftype == ""
  end, vim.api.nvim_tabpage_list_wins(0))

  Snacks.bufdelete(buf)
  local closed = not (vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted)
  if closed and #file_wins > 1 and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, false)
  end
end, { desc = "Close Window and Buffer" })
