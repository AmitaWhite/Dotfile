-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 줄바꿈
vim.opt.wrap = true
-- 단어 단위로 줄 바꿈
vim.opt.linebreak = true
-- SQLcl 사용시 , 결과 파싱 오류 방지 설정
-- vim.g.dbext_default_ORA_bin = "sql"
vim.opt.termguicolors = true

-- 전역 창 테두리 (nvim 0.11+). blink.cmp / mason / lspconfig float 등
-- winborder 를 존중하는 플러그인은 이 한 줄로 모두 rounded 처리됨
vim.opt.winborder = "rounded"
-- nvim 기본 팝업 메뉴(pum)는 winborder 를 따르지 않아 따로 준다 (nvim 0.12+). 스니펫 선택지 등이
-- blink 메뉴와 같은 둥근 테두리로 뜬다. 배경 투명은 colorscheme.lua 의 Pmenu
vim.opt.pumborder = vim.o.winborder

-- ghostty 가 background-opacity 0.85 + blur 라, 글자 뒤에 뭘 그릴수록 지저분해 보인다.
-- helix 화면처럼 비우기 위해 LazyVim 기본값 두 개를 끈다 (helix 쪽엔 아예 없는 기능들).
--   cursorline : 현재 줄에 불투명한 띠(#292e42)가 깔려 반투명 배경 위에서 가장 튄다
--   list       : 탭 화살표 · 헛공백 점 표시
-- 되돌리려면 true 로. 일시 토글은 :set cursorline! / :set list!
vim.opt.cursorline = false

-- 맞춤법 검사(LazyVim 이 markdown · text · gitcommit 에서 켠다)가 한글을 전부 오타로 그었다.
-- cjk 는 동아시아 문자(한글 포함)를 검사에서 빼는 특수 값 — 영어 오타 검사만 남는다 (:h spell-cjk)
vim.opt.spelllang = { "en", "cjk" }

-- modeline 끔: 파일 처음 · 끝 5줄의 "vim: / vi: / ex:" 를 설정으로 읽는 기능. 메모의 "- ex: `spread` …" 같은
-- 예시 줄을 설정으로 읽어 E518(Unknown option) 이 났다. 거의 안 쓰는 기능이고 남의 파일 설정이
-- 자동 적용되는 것이라 꺼 두는 편이 안전하다
vim.opt.modeline = false
vim.opt.list = false

-- mason 이 설치한 도구(tree-sitter-cli 등)를 mason 이 로드되기 전에도 찾을 수 있게 PATH 앞에 둔다.
-- mason 은 lazy-load 라, 대시보드에서 바로 :TSUpdate 하거나 :Lazy sync 의 build 단계에서는
-- 아직 PATH 에 없어 tree-sitter CLI 를 못 찾는다. (D3 — brew 의 tree-sitter-cli 는 Intel 맥에서 llvm+rust 를 끌어옴)
vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH

-- 커서는 모든 모드에서 두꺼운 블록, 글자를 칠 수 있는 모드(insert · 명령줄)에서만 깜빡인다.
-- 기본값과 다른 곳: insert 가 얇은 막대(ver25) 대신 블록, 명령줄(c)이 insert 쪽으로. replace(r)는 밑줄 그대로
-- 터미널에선 blinkon/blinkoff 가 있으면 깜빡이는 블록(DECSCUSR 1)을 보낸다. 셸 프롬프트도 깜빡이는 블록이라(fish) 모양이 같다
vim.opt.guicursor = {
  "n-v-sm:block",
  "i-c-ci-ve:block-blinkwait300-blinkon500-blinkoff500",
  "r-cr-o:hor20",
  "t:block-blinkon500-blinkoff500-TermCursor",
}

-- 위쪽 탭 줄을 그리지 않는다. 탭 번호는 상태줄에 있다 (util/filebar.lua).
-- 시작 화면(snacks dashboard)과 lualine 이 처음 값을 기억했다가 되돌리므로, 그보다 먼저 읽히는 여기에 둔다
vim.opt.showtabline = 0
-- 탭이 둘 이상일 때 저장한 세션에는 그때의 showtabline 값이 들어 있어, 복원하면(<leader>qs) 다시 켜진다
vim.api.nvim_create_autocmd("SessionLoadPost", {
  group = vim.api.nvim_create_augroup("my_no_tabline", { clear = true }),
  desc = "세션 복원 뒤에도 탭 줄을 끈다",
  callback = function()
    vim.o.showtabline = 0
  end,
})
