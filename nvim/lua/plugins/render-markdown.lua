-- markdown 을 읽을 때 커서가 지나가는 줄만 원문(# , ** , [링크](...))으로 바뀌어 헷갈렸다 (render-markdown 의 anti_conceal).
-- normal · 명령줄 모드에서는 커서 줄도 렌더링된 그대로 둔다. 고칠 땐 insert 로 들어가면 렌더링이 통째로 꺼져
-- 원문이 보인다 (render_modes 기본값이 n, c, t 라 insert 는 원래 렌더링하지 않는다).
-- 렌더링 전체를 잠깐 끄고 켜는 건 LazyVim 의 <leader>um
return {
  "MeanderingProgrammer/render-markdown.nvim",
  opts = {
    anti_conceal = {
      disabled_modes = { "n", "c" },
    },
  },
}
