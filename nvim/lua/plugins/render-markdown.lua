-- markdown 을 읽을 때 커서가 지나가는 줄만 원문(# , ** , [링크](...))으로 바뀌어 헷갈렸다 (render-markdown 의 anti_conceal).
-- normal · 명령줄 모드에서는 커서 줄도 렌더링된 그대로 둔다. 고칠 땐 insert 로 들어가면 렌더링이 통째로 꺼져
-- 원문이 보인다 (render_modes 기본값이 n, c, t 라 insert 는 원래 렌더링하지 않는다).
-- 렌더링 전체를 잠깐 끄고 켜는 건 LazyVim 의 <leader>um
--
-- 원문이 드러나는 길은 두 가지라 둘 다 막는다.
--   anti_conceal  : render-markdown 이 덧그린 것(제목 아이콘, 글머리표, 코드 블록 테두리 …)을 커서 줄에서 걷어낸다
--   concealcursor : nvim 이 숨긴 기호(**굵게**, `백틱`, 표의 | …)를 커서 줄에서 다시 보인다.
--                   render-markdown 은 렌더링 중 이 값을 ""(모든 모드에서 보임)로 둔다 → n, c 에선 숨긴 채로
return {
  "MeanderingProgrammer/render-markdown.nvim",
  opts = {
    anti_conceal = {
      disabled_modes = { "n", "c" },
    },
    win_options = {
      concealcursor = { rendered = "nc" },
    },
  },
}
