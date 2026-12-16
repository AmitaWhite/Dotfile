-- 커서 꼬리(smear-cursor extra)는 ghostty 밖에서만 켠다.
-- ghostty 는 셰이더(ghostty/shaders/cursor_smear.glsl)가 터미널 커서에 꼬리를 그려서, 둘 다 켜면 꼬리가 두 겹이 된다.
-- extra 의 cond(neovide 에서 끔)는 그대로 두고 조건만 더한다. cond 라서 꺼져 있어도 설치는 유지된다
return {
  "sphamba/smear-cursor.nvim",
  cond = vim.g.neovide == nil and vim.env.TERM_PROGRAM ~= "ghostty",
}
