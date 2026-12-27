# Dotfile

맥, CachyOS(niri + DankMaterialShell), WSL에서 같이 쓰는 설정 모음.
앱별 폴더에 설정을 두고 `link.sh`로 `~/.config` 아래에 심링크를 건다.

## 빠른 시작

```bash
git clone https://github.com/AmitaWhite/Dotfile.git ~/Dotfile
~/Dotfile/link.sh --dry-run   # 무엇을 바꿀지 먼저 보기
~/Dotfile/link.sh
```

필요한 도구, 언어별 툴체인, CachyOS 새 설치 순서는 [SETUP.md](SETUP.md)에 있다.
맥에서는 `brew install tree-sitter`를 하지 말 것. 라이브러리 패키지라 nvim이 실행되지 않게 된다(SETUP.md §5).

## 담는 것과 안 담는 것

LazyVim이나 DMS가 기본으로 해주는 건 그대로 쓰고, 내가 바꾼 것만 여기 둔다.
기본값과 같은 설정까지 들고 있으면 환경이 업데이트될 때마다 충돌이 난다.

| 담음                                                | 안 담음                                     |
| --------------------------------------------------- | ------------------------------------------- |
| 직접 바꾼 키맵, 옵션, 색 보정                       | 기본값과 같은 설정                          |
| OS별로 쓰는 프로그램 목록 ([TOOLS.md](TOOLS.md))    | 프로그램이 알아서 만드는 설정과 상태 파일   |
| 셸 설정 중 손으로 쓴 부분                           | fisher가 만드는 `conf.d/`, `fish_variables` |
| 도구가 직접 쓰는 설정의 사본 (`links.txt`의 `pull`) | DMS가 배경화면에서 뽑는 색 같은 생성값      |

nvim에 이 기준을 적용한 과정은 [REFACTOR.md](REFACTOR.md) Phase 1~5에 있다. 플러그인 설정 파일이 20개에서 10개로 줄었다.

## 구조

```txt
nvim/        Neovim (LazyVim). ~/.config/nvim 에 링크
ghostty/     config.mac, config.arch, shaders/(커서 꼬리 셰이더, 맥 · 리눅스 공용)
helix/       config.toml, languages.toml, themes/ (언어 서버는 nvim 의 mason 것을 같이 쓴다)
fish/        mac/, linux/
starship/    starship.toml
dprint/      dprint.jsonc. markdown 포맷 설정 (nvim, helix 공용)
zed/         settings.json(공용), keymap.mac.json, keymap.linux.json
fastfetch/   config.jsonc (linux)
linux/       niri, dms, foot, btop, qylock, matugen (linux 전용)
             matugen/templates: DMS 색으로 만드는 btop 테마, ghostty 탭 바, kime 설정
             bin/: screenshot-window(그림자 넣은 창 캡처), kime-follow-theme (~/.local/bin 에 링크)
             hypr 는 예전 설정이라 링크하지 않고 보관만
             setup.sh, packages.txt: CachyOS + DMS 새 설치용
windows/     파견지 회사 Windows 용. helix/(설정과 단계별 가이드), nvim/init.lua(플러그인 없는 단일 파일)
             link.sh 대상이 아니라 손으로 복사한다. 방법은 각 파일 머리말과 windows/helix/README.md
archive/     안 쓰지만 남겨둔 것 (wezterm, paneru, thunar, 예전 nvim 설정)
docs/        nvim 기능 가이드
link.sh      심링크 스크립트. 어디에 무엇을 거는지는 links.txt
```

## 문서

| 문서                               | 내용                                                                                                                              |
| ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| [SETUP.md](SETUP.md)               | 새 머신 세팅. 필요한 도구와 이유, 언어별 툴체인, 환경별 주의(§9), CachyOS + DMS 설치(§10), fisher와 sdkman(§11), 디스크 정리(§12) |
| [docs/guide.html](docs/guide.html) | nvim 기능 가이드. 상황별로 키를 직접 눌러보며 익히는 페이지                                                                       |
| [TOOLS.md](TOOLS.md)               | 쓰는 CLI/TUI 도구 목록                                                                                                            |
| [REFACTOR.md](REFACTOR.md)         | 정리하면서 내린 결정, 겪은 사고, 글쓰기 규칙                                                                                      |

---

## Neovim

### 설정 파일

`~/.config/nvim`은 `~/Dotfile/nvim`으로 가는 심링크다. 아래 경로는 `nvim/` 기준.

```txt
init.lua                  시작점. lua/config/lazy.lua 를 부른다
lazyvim.json              켜둔 extras 목록 (:LazyExtras 로 관리, 직접 고쳐도 된다)
lazy-lock.json            플러그인 버전 고정 (lazy.nvim 이 심링크를 따라 여기에 쓴다)
lua/config/
  lazy.lua                lazy.nvim 설정, 성능/UI 옵션 (extras 는 여기 적지 않는다)
  options.lua             vim 옵션 (wrap, winborder, mason bin PATH 등)
  keymaps.lua             개인 키맵. LazyVim 과 겹치지 않는 것만
  autocmds.lua            PDF 페이지 넘기기, 터미널 테마 따라가기
lua/plugins/*.lua         플러그인별 설정 (파일 하나에 플러그인 하나)
  lsp.lua                 LSP 서버 설정. extras 가 안 다루는 서버와 기본값을 바꾼 것만
  conform.lua             JS/TS 포맷터를 프로젝트에 따라 하나만 (prettier 또는 biome)
lua/util/jslint.lua       JS/TS 프로젝트가 eslint 를 쓰는지 biome 을 쓰는지 판단 (lsp.lua, conform.lua 가 같이 씀)
lua/util/filebar.lua      열어 둔 파일 이름을 상태줄과 창 위(winbar)에 그린다 (lualine.lua 가 씀)
```

옵션, 키맵, 자동명령은 LazyVim이 `VeryLazy` 시점에 불러온다.
다른 플러그인이 이미 잡은 키맵을 바꾸려면 `lua/config/keymaps.lua`에서 다시 정의해야 한다.

### nvim 설정 규칙 (자세한 건 REFACTOR.md)

- 뭔가 추가하기 전에 LazyVim이 이미 해주는지 확인한다 (`:LazyExtras`, LazyVim 소스 검색)
- 키맵은 LazyVim 그룹 prefix(`<leader>s` `t` `d` `n` `w` `<tab>`)를 쓰지 않는다
- 플러그인 설정은 `opts`로 한다. `config = function()`은 LazyVim 기본 설정을 통째로 덮어써서 쓰지 않는다
- extras는 `lazyvim.json`에만 둔다. `lazy.lua`에 `import = "lazyvim.plugins.extras.*"`를 직접 쓰지 않는다

### 개인 키맵

| 키                 | 모드         | 동작                                                                            |
| ------------------ | ------------ | ------------------------------------------------------------------------------- |
| `jk`               | i            | ESC                                                                             |
| `<leader>fh`       | n            | 오른쪽 세로 터미널 (snacks.terminal)                                            |
| `<C-\>`            | n, t         | 플로팅 터미널 열기/닫기 (터미널 안에서도)                                       |
| `<C-w>q`           | n            | 창과 버퍼를 같이 닫기 (Zed 와 같게). 창만은 `<leader>wd`, 버퍼만은 `<leader>bd` |
| `]p` / `[p` / `gp` | n (PDF 버퍼) | PDF 다음 / 이전 / 번호로 이동 (`autocmds.lua`, snacks에는 페이지 키가 없음)     |

나머지는 LazyVim 기본값이다. 자주 쓰는 것:

| 키                              | 동작                                         |
| ------------------------------- | -------------------------------------------- |
| `<leader>qq`                    | 전부 종료 (`:q`는 창 하나만 닫는다)          |
| `<C-/>` / `<leader>ft`          | 아래 터미널 열기/닫기                        |
| `<leader>-` / `<leader>\|`      | 창 가로 / 세로 분할, `<leader>wd`로 닫기     |
| `<leader><tab><tab>`            | 새 탭 (`<leader><tab>` 그룹)                 |
| `<leader>e`                     | 파일 탐색기 (snacks.explorer)                |
| `<leader><space>` / `<leader>/` | 파일 찾기 / grep (snacks.picker)             |
| `<leader>sh`                    | 도움말 검색                                  |
| `<leader>tt` / `tr` / `ts`      | 테스트 파일 실행 / 가장 가까운 테스트 / 요약 |
| `<leader>cD`                    | docstring 생성 (vim-doge)                    |
| `]t` / `[t`                     | 다음 / 이전 TODO 주석                        |

### extras와 언어 도구

전부 `lazyvim.json`에 있고 `:LazyExtras`로 켜고 끈다.

- 언어: clangd, docker, java, json, markdown, python, rust, sql, tailwind, toml, typescript(+biome), yaml
- 코딩: mini-surround
- 포맷/린트: prettier, eslint
- 디버그/테스트: dap.core, test.core (neotest + neotest-java)

`lua/plugins/lsp.lua`에서 직접 바꾼 것:

| 언어      | 서버                         | 비고                                                                                                                                                                                                                                                                                       |
| --------- | ---------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Python    | pyright + ruff               | 진단은 ruff만 낸다. pyright는 자동완성, 정의 이동, hover 담당 (타입 에러는 표시 안 됨)                                                                                                                                                                                                     |
| SQL       | postgres_lsp                 | sql extra에 LSP가 없어서 직접 추가                                                                                                                                                                                                                                                         |
| JS/TS     | vtsls + eslint 또는 biome    | 프로젝트에 eslint 설정이 있으면 eslint와 prettier, 없으면 biome이 검사와 포맷을 맡는다. biome.json이 없어도 biome 기본 규칙으로 돌고, 이때 들여쓰기만 prettier와 같은 공백 2칸으로 맞춘다. 린터가 붙은 버퍼에서는 vtsls의 "안 쓰는 변수, import" 진단을 버린다 (같은 경고가 두 번 뜨던 것) |
| HTML, JSP | html + emmet_language_server | JSP에서도 HTML 태그 완성과 Emmet. emmet은 html, jsp에만 켬 (React, CSS에는 안 켬)                                                                                                                                                                                                          |

Java(jdtls, lombok 포함)는 extras 기본값 그대로다. `build.gradle`이나 `pom.xml`을 저장하면 jdtls가 의존성을 다시 읽게 하는 것만 `autocmds.lua`에 더했다(밖에서 고쳤으면 `:JdtUpdateConfig`).
mason이 자동으로 까는 것은 `stylua`, `shellcheck`, `shfmt`, `lemminx`. rust-analyzer는 rustup 컴포넌트로 깐다(mason에서는 안 깐다).

### 알아둘 것

- 파일 찾기는 `snacks.picker`, 입력창은 `snacks.input`이다 (telescope와 dressing은 뺐다)
- `K`(hover)는 설명이 없으면 아무것도 띄우지 않는다. JS에서는 vtsls와 tailwindcss가 둘 다 답해서 "No information available" 알림이 두 개씩 떴다
- 창 테두리는 `options.lua`의 `vim.opt.winborder` 하나로 정한다. noice와 lazy 창은 이 옵션을 안 따라서 따로 설정했다
- 다크/라이트: nvim이 터미널 배경색을 보고 `tokyonight-day`나 `tokyonight-night`를 고른다. nvim을 켜둔 채 OS 테마를 바꾸면 터미널 창을 다시 클릭할 때 따라온다(`autocmds.lua`). 터미널도 OS 테마를 따라가게 해둬야 하는데, 리눅스는 DMS가 foot과 ghostty 색을 만들어 주고, 맥 ghostty는 `theme = light:TokyoNight Day,dark:TokyoNight Night`로 해뒀다. 왜 이렇게 했는지는 REFACTOR.md에 있다
- 색 테마는 tokyonight에 `transparent = true`
- 위쪽 버퍼라인은 껐다. 열어 둔 파일은 상태줄에 나오고(지금 파일만 또렷하게), 창을 나누면 창마다 맨 윗줄에 파일 이름이, 탭이 둘 이상이면 상태줄 오른쪽에 탭 번호가 나온다(`lua/util/filebar.lua`)
- Markdown: 포맷은 dprint가 한다(LazyVim 기본인 prettier 대신). 설정은 `dprint/dprint.jsonc` 하나이고 `~/.config/dprint`에 링크해서 helix도 같은 설정을 쓴다. 저장할 때 dprint 다음에 markdownlint가 돈다
- 맞춤법 검사는 영어만 한다(`spelllang = en,cjk`로 한글 제외). markdownlint는 `nvim/.markdownlint-cli2.yaml`에서 줄 길이, 빈 줄, HTML 같은 스타일 규칙을 끄고 쓴다

---

## 셸과 터미널

- fish + fisher. `reitzig/sdkman-for-fish`가 JDK를 잡아주므로 nvim은 fish 터미널에서 켠다
- ghostty: 주로 쓰는 터미널(맥, 리눅스 모두. 리눅스는 niri `Mod+T`). 이미지 표시(kitty graphics), 리가처를 지원하고 테마는 OS를 따라간다
- foot: 리눅스의 가벼운 보조 터미널. 리가처와 글자색을 따라가는 커서는 안 된다
- starship: 프롬프트. 윗줄에 경로와 git 변경 줄 수, 입력 줄 오른쪽에 git 상태, 버전, 시간
- yazi: 파일 매니저, zoxide: 자주 가는 폴더로 `cd`
- bat, tldr: cat, man 대신
- 에디터: helix(`hx`. 리눅스 패키지는 실행 파일이 `helix`라 fish에 `hx` 줄임말을 둔다), zed (리눅스에서는 `zeditor`)
- 리눅스 데스크톱 앱: 이미지 Loupe, PDF zathura, 파일 nautilus. 기본 앱 지정은 `linux/setup.sh apps`
