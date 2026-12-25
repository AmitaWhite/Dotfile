-- 상태줄: 배경 띠와 구분자 없이 글씨만. 모드는 helix 와 같은 세 글자(NOR · INS · VIS …)를 모드 색으로.
-- ghostty 가 반투명 + blur 라 글자 뒤에 칠한 띠가 지저분해 보여서 (cursorline · 들여쓰기 가이드를 끈 것과 같은 이유)
-- LazyVim 기본 lualine 의 색 블록 · 화살표 · 시계 · 업데이트 수 · git 변경 수 · 파일 아이콘 · % 위치를 뺐다.
--
--   NOR   nvim/lua/plugins/lualine.lua ●                ● 2  ● 1   main   42:17  🌙
--
-- 색은 tokyonight 팔레트에서 직접 고른다. 흐린 글씨는 night 에선 comment, day 에선 한 단계 진한 fg_dark
-- (day 의 comment 는 밝게 블러된 배경 위에서 잘 안 읽힌다). OS 테마가 바뀌어 colorscheme 이 다시 불리면 같이 바뀐다.

local MODES = {
  n = "NOR",
  no = "NOR",
  i = "INS",
  ic = "INS",
  v = "VIS",
  V = "VIS",
  ["\22"] = "VIS", -- Ctrl-V (블록 선택)
  s = "SEL",
  S = "SEL",
  ["\19"] = "SEL",
  R = "REP",
  c = "CMD",
  t = "TER",
}

local function mode_abbr()
  local m = vim.api.nvim_get_mode().mode
  return MODES[m] or MODES[m:sub(1, 1)] or m:upper():sub(1, 3)
end

-- 모드 약어 → 하이라이트 그룹 (색은 set_highlights 에서)
local function mode_hl()
  return "LualineMode" .. mode_abbr()
end

local function set_highlights()
  local style = (vim.g.colors_name or ""):match("^tokyonight%-(%a+)$")
  local ok, c = false, nil
  if style then
    ok, c = pcall(function()
      return require("tokyonight.colors").setup({ style = style })
    end)
  end
  local set = vim.api.nvim_set_hl
  if not ok then
    -- tokyonight 가 아닐 때: 테마의 기존 그룹을 빌린다
    for abbr, link in pairs({ NOR = "Function", INS = "String", VIS = "Statement", SEL = "Statement" }) do
      set(0, "LualineMode" .. abbr, { link = link })
    end
    for abbr, link in pairs({ REP = "Error", CMD = "Constant", TER = "Type" }) do
      set(0, "LualineMode" .. abbr, { link = link })
    end
    set(0, "LualineDim", { link = "Comment" })
    set(0, "LualineText", { link = "Normal" })
    return
  end
  local modes = {
    NOR = c.blue,
    INS = c.green,
    VIS = c.magenta,
    SEL = c.magenta,
    REP = c.red,
    CMD = c.yellow,
    TER = c.teal,
  }
  for abbr, fg in pairs(modes) do
    set(0, "LualineMode" .. abbr, { fg = fg, bold = true })
  end
  set(0, "LualineDim", { fg = style == "day" and c.fg_dark or c.comment })
  set(0, "LualineText", { fg = c.fg })
  -- lualine 이 덮지 않는 틈(창 사이 등)에도 띠가 남지 않게
  set(0, "StatusLine", { fg = c.fg, bg = "NONE" })
  set(0, "StatusLineNC", { fg = c.fg_gutter, bg = "NONE" })
end

-- 경로를 폴더(흐리게)와 파일 이름(또렷하게)으로 나눈다. 현재 폴더 기준, 길면 앞 폴더 하나 … 마지막 둘
local function split_path()
  local path = vim.fn.expand("%:~:.")
  if path == "" then
    return "", ""
  end
  local parts = vim.split(path, "/", { plain = true })
  local name = table.remove(parts)
  if #parts > 3 then
    parts = { parts[1], "…", parts[#parts - 1], parts[#parts] }
  end
  return #parts > 0 and table.concat(parts, "/") .. "/" or "", name
end

local function wide()
  return vim.o.columns > 90
end

return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    set_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("lualine_minimal", { clear = true }),
      callback = set_highlights,
    })

    -- 모든 칸의 배경을 비운 테마. 글자색은 칸마다 color 로 준다
    local clear = { a = { bg = "NONE" }, b = { bg = "NONE" }, c = { bg = "NONE" } }
    local theme = {}
    for _, m in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal", "inactive" }) do
      theme[m] = clear
    end

    opts.options.theme = theme
    opts.options.section_separators = ""
    opts.options.component_separators = ""

    opts.sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = {
        { mode_abbr, color = mode_hl, padding = { left = 1, right = 2 } },
        {
          function()
            return (split_path())
          end,
          color = "LualineDim",
          padding = 0,
        },
        {
          function()
            local _, name = split_path()
            return name
          end,
          color = "LualineText",
          padding = 0,
        },
        {
          function()
            return vim.bo.modified and "●" or ""
          end,
          color = "LualineDim",
          padding = { left = 1, right = 0 },
        },
        {
          function()
            return (vim.bo.readonly or not vim.bo.modifiable) and "[readonly]" or ""
          end,
          color = "LualineDim",
          padding = { left = 1, right = 0 },
        },
      },
      lualine_x = {
        -- 매크로 녹화 중 (recording @q)
        -- stylua: ignore
        {
          function() return require("noice").api.status.mode.get() end,
          cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
          color = "LualineModeCMD",
        },
        -- 디버깅 중일 때만
        -- stylua: ignore
        {
          function() return "  " .. require("dap").status() end,
          cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
          color = "LualineModeREP",
        },
        -- visual 에서 고른 줄 수 (한 줄 안이면 글자 수)
        {
          function()
            local m = vim.fn.mode()
            local lines = math.abs(vim.fn.line("v") - vim.fn.line(".")) + 1
            if m == "v" and lines == 1 then
              return (math.abs(vim.fn.col("v") - vim.fn.col(".")) + 1) .. " chars"
            end
            return lines .. (lines == 1 and " line" or " lines")
          end,
          cond = function()
            return vim.fn.mode():find("^[vV\22]") ~= nil
          end,
          color = "LualineDim",
        },
        {
          "diagnostics",
          symbols = { error = "● ", warn = "● ", info = "● ", hint = "● " },
          diagnostics_color = {
            error = "DiagnosticError",
            warn = "DiagnosticWarn",
            info = "DiagnosticInfo",
            hint = "DiagnosticHint",
          },
          padding = { left = 1, right = 2 },
        },
        -- 인코딩 · 줄끝은 utf-8 · unix 가 아닐 때만
        {
          function()
            local enc = vim.bo.fileencoding
            local out = {}
            if enc ~= "" and enc ~= "utf-8" then
              table.insert(out, enc)
            end
            if vim.bo.fileformat ~= "unix" then
              table.insert(out, vim.bo.fileformat)
            end
            return table.concat(out, " ")
          end,
          color = "LualineDim",
        },
        -- 좁은 창에선 브랜치부터 숨긴다
        { "branch", icon = "", color = "LualineDim", cond = wide, padding = { left = 1, right = 2 } },
        { "location", fmt = vim.trim, color = "LualineText", padding = { left = 0, right = 2 } },
        {
          function()
            return "🌙"
          end,
          padding = { left = 0, right = 1 },
        },
      },
      lualine_y = {},
      lualine_z = {},
    }
    -- LazyVim 기본은 경로 옆에 커서가 있는 함수 · 클래스 이름(trouble)을 붙이는데, sections 를 통째로 바꿔서 빠진다.
    -- 한 줄을 비워 두려는 것이라 일부러 다시 넣지 않는다. 기호 목록은 <leader>ss
  end,
}
