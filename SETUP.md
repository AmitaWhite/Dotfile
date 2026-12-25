# 새 환경 세팅

이 저장소를 받아 **macOS · Arch/CachyOS · WSL(Arch)** 어디서든 같은 nvim 을 쓰기 위한 절차.
"무엇을 왜 깔아야 하는지"까지 적는다. 개인 취향 도구는 [TOOLS.md](TOOLS.md), 키 사용법은 [docs/guide.html](docs/guide.html).

## 0. 한눈에

```txt
1. git clone https://github.com/AmitaWhite/Dotfile.git ~/Dotfile
2. ~/Dotfile/link.sh --dry-run  →  ~/Dotfile/link.sh     (§1)
3. 필수 도구 설치 (§2)  ← 이것만 있으면 nvim 은 뜬다
4. 언어 툴체인 (§3)      ← 쓰는 언어만
5. 선택 기능 (§4)        ← 이미지·PDF·DB 등
6. nvim 첫 실행 → :Lazy sync → :checkhealth (§6)
```

**CachyOS + DankMaterialShell(niri) 를 새로 깔 때는 §10 의 `linux/setup.sh` 하나로** 패키지 · 링크 · DMS 설정 복원 ·
로그인/잠금 화면까지 맞춘다 (위 2~5 의 리눅스 부분을 포함).

## 1. 심링크 — `link.sh` + `links.txt`

저장소는 `~/Dotfile` 에 두고, 실제 경로엔 **심링크만** 있다. 어디에 무엇이 걸리는지는 [links.txt](links.txt) 한 파일이 전부다
(`<플랫폼> <저장소 경로> <실제 경로> [모드]`, 플랫폼은 `all` / `mac` / `linux`, WSL 은 linux).
숨김 폴더로 받아지지 않게 clone 대상을 `~/Dotfile` 로 준다. `link.sh` 는 자기 위치(`$0` 의 디렉토리)를 저장소로 보므로
위치를 옮겨도 동작하고, 옮긴 뒤 `link.sh` 를 다시 돌리면 옛 위치를 가리키던 링크가 `relink` 된다.
(예전 위치 `~/.dotfiles` 에서 옮길 때: `mv ~/.dotfiles ~/Dotfile && ~/Dotfile/link.sh`.
GitHub 저장소 이름도 `.dotfile` → `Dotfile` 로 바뀌었다 — 옛 주소는 리다이렉트되지만 `git remote set-url origin https://github.com/AmitaWhite/Dotfile.git` 권장 — 인증은 HTTPS)

```bash
~/Dotfile/link.sh --dry-run     # 무엇을 할지만 본다
~/Dotfile/link.sh               # 현재 플랫폼 항목 링크
~/Dotfile/link.sh --pull        # 도구가 소유한 설정을 시스템 → 저장소로 가져온다 (스냅샷)
~/Dotfile/link.sh --restore     # 그 스냅샷을 저장소 → 시스템으로 되돌린다 (재설치 후 1회)
~/Dotfile/link.sh --unlink      # 이 스크립트가 건 링크만 해제
```

**모드** (4번째 칸, 생략하면 `link`):

| 모드   | 소유자 | 동작                                                                                             |
| ------ | ------ | ------------------------------------------------------------------------------------------------ |
| `link` | 저장소 | 실제 경로에 심링크를 건다. 저장소가 진실 — 시스템에서 바꾸면 되돌아간다                          |
| `pull` | 도구   | 링크하지 않는다. `--pull` 이면 시스템 → 저장소(스냅샷), `--restore` 면 저장소 → 시스템(1회 복원) |

`pull` 은 **고정이 아니라 스냅샷**이다. 평소엔 DMS 설정 화면에서 마음껏 바꾸고, 남겨두고 싶을 때 `--pull` → 커밋.
저장소엔 마지막으로 찍은 상태가 남고, 포맷 후엔 `--restore` 로 그 상태에서 다시 시작한다. 그 뒤로는 다시 도구가 주인이다.

`pull` 이 필요한 이유: DankMaterialShell 처럼 **도구가 설정 파일을 직접 쓰는** 경우, 저장 시
임시 파일 + rename 으로 **심링크가 일반 파일로 대체**된다. 그러면 다음 `link.sh` 가 그걸 실파일로 보고
`.pre-link-<시각>` 으로 백업한 뒤 저장소 것을 되돌려, 도구의 변경이 사라진 것처럼 보인다.
`pull` 항목은 평소 실행에서 `pull?` 로만 표시되고 건드리지 않는다. 반영하려면:

```bash
~/Dotfile/link.sh --pull && cd ~/Dotfile && git diff   # 확인 후 커밋
```

### 1-1. CachyOS + DMS 재설치 후 복원

DMS 는 첫 실행 때 `~/.config/niri/dms/*` · `settings.json` 을 기본값으로 만든다. 복원은 **그 다음에** 한다.

```bash
# CachyOS(No desktop) → niri + DMS 설치 → 로그인해서 DMS 를 한 번 띄운 상태에서
~/Dotfile/link.sh                       # link 항목 (nvim · foot · fish …)
~/Dotfile/link.sh --restore --dry-run   # 무엇을 덮을지 확인
~/Dotfile/link.sh --restore             # 기존 파일은 *.pre-restore-<시각> 으로 백업
dms restart                               # 실행 중인 DMS 가 메모리의 기본값으로 덮어쓰지 않게 바로 재시작
```

복원 대상 (`links.txt` 의 `pull`): niri `config.kdl`, `dms/binds.kdl` · `layout.kdl` · `input.kdl`, DMS `settings.json` · `plugin_settings.json` · `plugins.lock.json`.
DMS **플러그인**(지금은 Wallpaper Carousel)은 lock 파일만으론 안 깔린다 — `dms plugins restore ~/.config/dms/plugins.lock.json`
(setup.sh `restore` 단계가 한다. 플러그인을 새로 깔거나 지운 뒤엔 `dms plugins lock` → `--pull` 로 lock 을 갱신해 커밋)
색(`colors.kdl`, `dank-colors.ini`, ghostty `dankcolors` …)은 배경화면에서 다시 생성되므로 담지 않는다.
`outputs.kdl` 은 모니터마다 달라 담지 않는다 — DMS 디스플레이 설정에서 새로 잡는다.

동작 규칙:

- 이미 올바른 링크면 `ok`, 다른 곳을 가리키는 링크면 `relink`(백업 없음 — 링크는 데이터가 아니다)
- **실파일이 있으면 절대 덮어쓰지 않고** `<파일>.pre-link-<시각>` 으로 옮긴다. 내용 확인 후 지우면 된다
- 저장소 쪽 파일이 없으면 `SKIP` (매니페스트 오타 방지)

새 앱을 번들에 넣을 때: 파일을 앱 디렉토리에 두고 `links.txt` 에 한 줄 추가 → `link.sh`.

주의:

- `~/.config/nvim` 자체가 `~/Dotfile/nvim` 링크다. lazy.nvim 은 `stdpath("config")` 를 통해 링크 너머의 `lazy-lock.json` 에 쓴다 (확인됨)
- fish 는 `config.fish` · `fish_plugins` · `functions/fish_greeting.fish` 만 링크. `conf.d/`·`fish_variables` 는 fisher/fish 가 만드는 머신 상태라 저장소에 없다. 새 머신에선 fisher 설치 후 `fisher update` 로 `fish_plugins` 목록이 복원된다 (§11, linux 는 `setup.sh shell` 이 해 준다)
- `linux/` 의 niri · dms · foot · btop · kime 는 Wayland 세션에서만 의미 있다 (hypr 는 링크하지 않고 보관만). 파일 관리자는 nautilus — thunar 설정은 `archive/thunar`

## 2. 필수 — 없으면 `:checkhealth` 가 빨갛다

| 도구                                  | 왜 필요한가                                                      | mac (brew)                                                                                     | Arch (pacman)            |
| ------------------------------------- | ---------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- | ------------------------ |
| **neovim ≥ 0.11** (현재 0.12.5)       | `winborder`, 배경 자동 감지, `vim.lsp.config` 사용               | `neovim`                                                                                       | `neovim`                 |
| **git, curl, wget, unzip, gzip, tar** | lazy.nvim 플러그인 clone, mason 이 LSP/포매터 다운로드·압축 해제 | 기본 + `wget`                                                                                  | `base` + `wget unzip`    |
| **C 컴파일러**                        | treesitter 파서 컴파일                                           | `xcode-select --install`                                                                       | `base-devel`             |
| **ripgrep (`rg`), fd**                | 파일·문자열 검색 (snacks.picker, grep)                           | `cargo install --locked ripgrep fd-find` (TOOLS.md 머리말)                                     | `ripgrep fd`             |
| **fzf**                               | 퍼지 검색 백엔드                                                 | `fzf`                                                                                          | `fzf`                    |
| **lazygit**                           | Git UI (`<leader>gg`)                                            | `lazygit`                                                                                      | `lazygit`                |
| **Nerd Font**                         | 아이콘 (mini.icons, lualine, 탐색기)                             | `--cask font-jetbrains-mono-nerd-font`                                                         | `ttf-jetbrainsmono-nerd` |
| **node + npm**                        | mason 이 설치하는 LSP 대부분이 node 로 실행됨 (아래 §5)          | `cargo install --locked fnm` 후 `fnm install --lts`. brew node 는 쓰지 말 것 (TOOLS.md 머리말) | `nodejs npm`             |
| **python3 + pip/venv**                | ruff·debugpy·sqlfluff 실행, venv 선택                            | `uv` 권장 (공식 설치 스크립트)                                                                 | `python uv`              |

터미널: 이미지 렌더(snacks.image)는 **kitty graphics protocol** 지원 터미널(ghostty · kitty · wezterm)에서만 된다. foot/기본 Terminal.app/WSL 콘솔은 안 됨.

## 3. 언어 툴체인 — 쓰는 언어만

LSP 자체는 mason 이 자동 설치하지만, **런타임/툴체인은 시스템에 있어야** 한다.

| 언어         | 필요한 것                                           | 왜                                                                                                                                                                                                                  | 설치                                                                                                                                                                                      |
| ------------ | --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Java**     | JDK 21+ (`JAVA_HOME`)                               | jdtls 가 JDK 21 이상에서만 실행. lombok 은 java extra 가 자동 주입                                                                                                                                                  | **sdkman** `sdk install java 21.0.10-amzn`. fish 는 fisher 의 `reitzig/sdkman-for-fish` 가 `conf.d/sdk.fish` 로 초기화 → **nvim 을 fish 터미널에서 실행**해야 java 가 잡힌다 (GUI 런처 ✘) |
| **Rust**     | rustup + `rust-analyzer` 컴포넌트                   | mason 것은 툴체인과 버전이 어긋날 수 있어 rustup 으로 통일 (D4)                                                                                                                                                     | `rustup component add rust-analyzer`. 디버거 codelldb 는 mason                                                                                                                            |
| **Python**   | python3, uv                                         | pyright(완성·이동) + ruff(진단·포맷). 진단은 ruff 만 (D1)                                                                                                                                                           | `uv python install 3.13`. 프로젝트 venv 는 `<leader>cv` 로 선택                                                                                                                           |
| **TS/JS**    | node                                                | vtsls · eslint · biome · prettier 전부 node. 디버그 실행기는 `tsx` 있으면 사용                                                                                                                                      | `npm i -g tsx` (선택)                                                                                                                                                                     |
| **C/C++**    | clangd (mason) + 프로젝트의 `compile_commands.json` | 없으면 헤더 못 찾음                                                                                                                                                                                                 | CMake: `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`, 또는 `bear`                                                                                                                                  |
| **SQL**      | DB 클라이언트 바이너리                              | vim-dadbod 가 `psql`/`mysql`/`sqlite3` 를 **셸로 호출**한다. LSP 는 postgres_lsp(mason) — 단 **프로젝트 루트에 `postgres-language-server.jsonc` 가 있어야 붙는다** (`workspace_required`). 낱개 .sql 파일엔 안 붙음 | `postgresql`(psql), `mysql-client`, `sqlite`. 프로젝트에서 `postgres-language-server init`                                                                                                |
| **Docker**   | (없음)                                              | dockerls · hadolint 모두 mason                                                                                                                                                                                      |                                                                                                                                                                                           |
| **Markdown** | (없음)                                              | markdown-preview 는 첫 빌드 때 바이너리 다운로드(인터넷 필요)                                                                                                                                                       |                                                                                                                                                                                           |

## 4. 선택 기능

| 기능                        | 필요한 것                                                                                                                      | 설치                                                 |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------- |
| 이미지 렌더 (png/jpg/webp…) | `imagemagick`                                                                                                                  | `brew install imagemagick` / `pacman -S imagemagick` |
| **PDF 렌더**                | imagemagick + **ghostscript (`gs`)** — imagemagick 이 PDF 를 gs 에 위임. `magick -list format` 에 PDF 가 있어도 gs 없으면 실패 | `brew install ghostscript` / `pacman -S ghostscript` |
| Mermaid 다이어그램          | `mmdc`                                                                                                                         | `npm i -g @mermaid-js/mermaid-cli`                   |
| LaTeX 수식 렌더             | `tectonic` 또는 `pdflatex`                                                                                                     | `brew install tectonic`                              |
| 클립보드 (Linux)            | `wl-clipboard`(Wayland) / `xclip`(X11)                                                                                         | WSL 은 `win32yank`                                   |
| 셸 편의                     | `bat`(프리뷰 하이라이트) `eza`(ls)                                                                                             | TOOLS.md                                             |

## 5. mason 이 자동 설치하는 것과 그 런타임

`:Mason` 에서 확인. **런타임이 없으면 설치는 돼도 실행이 안 된다.**

| 런타임               | mason 패키지                                                                                                                                                                                                             |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| node                 | vtsls, eslint-lsp, biome, prettier, tailwindcss-language-server, json-lsp, yaml-language-server, dockerfile-language-server, docker-compose-language-service, markdownlint-cli2, markdown-toc, pyright, js-debug-adapter |
| python               | ruff, debugpy, sqlfluff                                                                                                                                                                                                  |
| JDK                  | jdtls, java-debug-adapter, java-test, lemminx                                                                                                                                                                            |
| 없음 (정적 바이너리) | clangd, codelldb, lua-language-server, marksman, shellcheck, shfmt, stylua, taplo, hadolint, postgres-language-server, tree-sitter-cli, dprint                                                                           |

Go · luarocks · PHP · julia 는 `:checkhealth mason` 이 경고하지만 **현재 패키지엔 불필요**.

dprint(markdown 포맷터)는 실행 파일만 mason 으로 받고, markdown 플러그인은 처음 포맷할 때 인터넷에서 받아 캐시한다
(맥 `~/Library/Caches/dprint`, 리눅스 `~/.cache/dprint`). 새 머신에서 오프라인이면 첫 포맷이 실패한다.
설정은 `dprint/dprint.jsonc` 를 `~/.config/dprint/dprint.jsonc` 에 링크한 것이다 (`link.sh`).
맥은 `~/Library/Application Support/dprint` 폴더가 있으면 그쪽 설정을 먼저 쓰니, 그 폴더를 만들지 말 것.

`tree-sitter-cli` 는 mason 것을 쓴다. `options.lua` 가 시작 시 `~/.local/share/nvim/mason/bin` 을 PATH 앞에 넣어
mason 이 로드되기 전(대시보드 `:TSUpdate`, `:Lazy sync` build)에도 찾는다.
⚠️ mac 에서 `brew install tree-sitter` 는 **라이브러리**라 nvim 링크를 깨고, `tree-sitter-cli` 는 Intel 맥에서 llvm+rust 를 끌어온다 — 둘 다 쓰지 말 것.

## 6. 첫 실행 체크리스트

```txt
nvim                      플러그인 자동 설치 (lazy.nvim bootstrap). 끝나면 :q 후 재실행
:Lazy sync                lazy-lock.json 기준으로 플러그인 정렬
:Mason                    ensure_installed 자동 진행 확인 (실패한 게 있으면 런타임 §3/§5 확인)
:TSUpdate                 treesitter 파서
:checkhealth lazyvim      필수 도구
:checkhealth mason        런타임
:checkhealth snacks       이미지/터미널 지원
:checkhealth which-key    키맵 충돌 (내 설정 기인 0 이어야 정상)
```

그 다음 언어별로 파일 하나 열어 확인: `:LspInfo` 에 서버가 붙는지, `<leader>cf` 포맷, `]d` 진단 이동.

## 7. 설정 플래그 (LazyVim `vim.g.*`) — 현재값

바꾸려면 `lua/config/options.lua` 에서 **lazy 로드 전에** 설정해야 한다.

| 플래그                          | 현재            | 의미                                            |
| ------------------------------- | --------------- | ----------------------------------------------- |
| `lazyvim_python_lsp`            | `pyright`       | `basedpyright` 로 교체 가능                     |
| `lazyvim_python_ruff`           | `ruff`          |                                                 |
| `lazyvim_rust_diagnostics`      | `rust-analyzer` | `bacon-ls` 로 교체 가능                         |
| `lazyvim_ts_lsp`                | `vtsls`         | `tsgo` 실험 가능                                |
| `lazyvim_prettier_needs_config` | `false`         | true 면 프로젝트에 prettier 설정 있을 때만 포맷 |
| `lazyvim_eslint_auto_format`    | `true`          | 저장 시 eslint fix                              |

## 8. 머신별 상태 (저장소 밖, 백업 대상 아님)

| 경로                                             | 내용                                                                   |
| ------------------------------------------------ | ---------------------------------------------------------------------- |
| `~/.local/share/nvim/lazy/`                      | 플러그인 본체 (lazy-lock.json 으로 재현)                               |
| `~/.local/share/nvim/mason/`                     | LSP/포매터 바이너리                                                    |
| `~/.local/share/nvim/dadbod_ui/connections.json` | **DB 접속 정보** — `:DBUIAddConnection` 으로 등록. 저장소에 넣지 말 것 |
| `~/.local/state/nvim/`                           | 세션·undo·shada                                                        |

## 9. 환경별 주의

- **macOS (Intel)**: Homebrew 가 x86_64 지원을 종료해 bottle 이 없는 포뮬러는 소스 빌드로 빠진다. nvim 런타임 의존성(tree-sitter, libuv)은 단독 업그레이드 금지 — `brew upgrade` 로 함께.
- **linux 주 터미널은 ghostty** (niri `Mod+T`, 2026-10-22~). foot 은 가벼운 보조 — 둘 다 DMS 색 · 글꼴 · 여백 · nvim day/night 가 같다.
  foot 에 없는 것:
  - 리가처: foot 은 설계상 미지원. JetBrains Mono 의 `=>` `!=` 등은 ghostty 에서만
  - 글자색에 따라 바뀌는 커서(helix 모양): ghostty 의 `cursor-invert-fg-bg` 기능. foot 의 커서는 고정 두 색뿐이고,
    지금은 DMS 의 `dank-colors.ini` 가 `cursor = fff8f6 715952`(Material primary)로 정한다.
    helix 는 커서를 직접 그려 어느 터미널에서나 그 모양이지만, nvim 은 터미널 커서를 쓴다
  - 커서 꼬리: ghostty 의 `custom-shader`(`ghostty/shaders/cursor_smear.glsl`). foot 에는 셰이더가 없어서
    foot 안의 nvim 은 smear-cursor 가 대신 그린다(`TERM_PROGRAM` 이 ghostty 가 아닐 때만 켜짐)
  - 커서 깜빡임: 늘 두꺼운 블록이고 fish 프롬프트와 nvim insert, 명령줄에서만 깜빡인다. 깜빡임은 프로그램이
    DECSCUSR 로 요청하므로(fish `cursor_blink_at_prompt`, nvim `guicursor`) foot 에서도 같다. helix 는 커서를 직접 그려 블록이지만 깜빡이지 않는다
- **ghostty 단축키 (linux, `ghostty/config.arch`)** — Super = Cmd. Super 조합은 niri 가 먼저 가져가므로 niri 에서 빈 키만 쓴다

  | 키                                           | 동작                                       |
  | -------------------------------------------- | ------------------------------------------ |
  | `Super+D` / `Super+Shift+D`                  | 오른쪽 / 아래로 분할 (맥 ⌘D · ⌘⇧D)         |
  | `Ctrl+Alt+←↑↓→` · `Super+Ctrl+[ ]`           | 분할 사이 이동 · 이전/다음 분할            |
  | `Super+Ctrl+Shift+←↑↓→` · `Ctrl+Shift+Enter` | 분할 크기 · 현재 분할만 크게               |
  | `Super+W`                                    | 현재 분할 닫기 (마지막이면 탭 닫힘, 맥 ⌘W) |
  | `Ctrl+Shift+T` / `Ctrl+Shift+W`              | 새 탭 / 탭 통째로 닫기                     |
  | `Ctrl+1~9`                                   | 번호 탭으로 (기본 Alt+1~9 는 지움)         |

  `Ctrl+T` · `Ctrl+W` 로 탭을 열고 닫지 않는 이유: ghostty 가 가로채면 nvim 의 창 명령(`Ctrl+W h/j/k/l` …) ·
  셸의 단어 지우기 · fzf 의 파일 찾기(`Ctrl+T`)가 막힌다. 맥은 Cmd 가 터미널 프로그램으로 안 가서 괜찮은 것.
  niri 쪽: 새 터미널 `Mod+T` = ghostty(`gtk-single-instance` 로 창만 새로), 브라우저 `Mod+B`(`Mod+W` 를 비우려고 옮김)
  ghostty 는 첫 실행이 느려(GTK4 + GPU 렌더러 준비) 로그인 때 창 없이 미리 띄우고(`config.kdl` 의 `spawn-at-startup`),
  마지막 창을 닫아도 끄지 않는다(`quit-after-last-window-closed = false`). 대기 중 약 30MB
- **Arch / CachyOS**: 대부분 pacman 에 있음. `ttf-jetbrains-mono-nerd`, `wl-clipboard`. 고른 패키지 전체는 [linux/packages.txt](linux/packages.txt) (§10).
- **한글 입력 (kime, CachyOS + DMS niri)**: 공식 저장소에 없어 AUR(`paru -S kime`). 자동 시작은 kime 패키지가 `/etc/xdg/autostart/kime.desktop` 로 등록한다
  (지금 기기엔 DMS 시작 앱으로 만든 `~/.config/autostart/kime.desktop` 가 이를 덮지만 결과는 같다 — 따로 할 일 없음).
  설정은 matugen 템플릿 `linux/matugen/templates/kime.yaml`에서 DMS가 만든다. **한영 = 우측 Command(`SuperR`)**, 우측 Option 은 일반 Alt 로 돌려줌.
  트레이 아이콘이 DMS 다크에선 흰색, 라이트에선 검은색이 되도록 템플릿으로 바꿨다 (kime 아이콘 색은 Black, White 둘뿐이라 다크 트레이에서 검은 아이콘이 묻혔다).
  모드가 바뀌면 `linux/bin/kime-follow-theme`이 kime을 다시 시작한다 (1초쯤 입력이 끊긴다). 설정을 고칠 때는 템플릿을 고치고 DMS 다크/라이트를 한 번 오간다
  - `global_hotkeys` 는 맵 통째 교체라 기본 항목(Hangul · Super-Space · Esc …)도 함께 적혀 있다. 키 이름은 kime 엔진 기준(`SuperR` `AltR` `ControlR` …)
  - 우측 Command 는 niri 의 Mod 이기도 하다. 단독으로 눌렀다 떼면 한영, 누른 채 다른 키면 niri 단축키
  - 키가 안 먹으면 `wev -f wl_keyboard:key` 로 키 이름 확인 (MacBook 은 `hid_apple swap_opt_cmd=0` 에서 `Super_R`)
  - `kime-check` 의 `GTK_IM_MODULE` / `QT_IM_MODULE` Fail 은 Wayland 네이티브 앱에선 무시해도 된다.
    Chrome · Electron · 일부 Qt 앱에서 한글이 안 써지면 그때 환경변수 / 앱 플래그를 손본다
- **WSL(Arch)**: 클립보드 `win32yank`, 이미지 렌더는 Windows Terminal 이 kitty protocol 을 지원하지 않아 ✘. `:checkhealth snacks` 로 확인.
- 다크/라이트: nvim 이 **터미널 배경색**을 감지한다. 터미널 테마가 OS 를 따라가게 설정해야 nvim 도 따라간다 (ghostty: `theme = light:TokyoNight Day,dark:TokyoNight Moon`).

## 10. CachyOS + DankMaterialShell 새 설치 — `linux/setup.sh`

MacBook Air 2014 에서 쓰는 구성. 순서가 중요하다 — DMS 가 기본 파일을 만든 **뒤에** 저장소 상태로 덮는다.

```txt
1. CachyOS 설치 프로그램 → 데스크톱 "No desktop"
   (MacBook Air 2014: Broadcom Wi-Fi 는 기본으로 안 잡힌다. 휴대폰 USB 테더링으로 연결하면
    설치 프로그램이 하드웨어를 감지해 broadcom-wl-dkms 를 자동으로 넣는다 — packages.txt 엔 적지 않음)
2. curl -fsSL https://install.duxlabs.dev | sh         DMS 설치 프로그램 (niri · quickshell · ghostty · matugen …)
3. 재부팅 → niri 세션에 로그인해 DMS 를 한 번 띄운다      ~/.config/niri/dms/* · settings.json 생성
4. git clone https://github.com/AmitaWhite/Dotfile.git ~/Dotfile
5. ~/Dotfile/linux/setup.sh --dry-run  →  ~/Dotfile/linux/setup.sh
6. 재부팅 (SDDM 로그인 화면 확인)
```

DankMaterialShell(DMS)은 2026-11에 Dux Shell(duxlabs-dev)로 이름이 바뀌었다. pacman 패키지는 `dux-shell`이 `dms-shell`을 대신한다.
명령(`dms`), 서비스(`dms.service`), niri 쪽 폴더(`~/.config/niri/dms`)는 그대로라 이 문서의 DMS 는 Dux Shell 로 읽으면 된다.
설정 폴더는 `~/.config/dms`로, 상태 폴더는 `~/.local/state/dms`로 옮겨졌다. 전부터 쓰던 머신에는 옛 이름 `DankMaterialShell`이 심링크로 남아 있다.
`dms migrate dux`는 Debian, openSUSE 의 패키지 저장소를 옮기는 명령이라 CachyOS 에서는 필요 없다.

`setup.sh` 가 하는 일 (단계 이름으로 골라 돌릴 수 있다: `setup.sh qylock`). 여러 번 돌려도 이미 된 단계는 건너뛴다.

| 단계       | 내용                                                                                                                    |
| ---------- | ----------------------------------------------------------------------------------------------------------------------- |
| `packages` | [linux/packages.txt](linux/packages.txt) 에서 빠진 것만 `pacman -S --needed` → `paru -S --needed`. `dms` 항목은 확인만  |
| `link`     | `link.sh` — nvim · foot · fish · kime … 심링크                                                                          |
| `shell`    | fisher + `fish_plugins` 의 플러그인, sdkman + JDK (`JAVA_ID=… setup.sh shell` 로 버전 변경) — §11                       |
| `restore`  | `link.sh --restore` — DMS · niri 설정 스냅샷(§1-1). 덮기 전에 묻는다. 이어서 `dms plugins restore` 로 DMS 플러그인 설치 |
| `qylock`   | 로그인 · 잠금 화면 (아래). sudo 가 필요하다                                                                             |
| `apps`     | 기본 앱. 이미지는 Loupe, PDF 와 전자책은 zathura (지정이 없으면 이미지는 zen 브라우저, PDF 는 onlyoffice 가 연다)       |

### 10-1. 패키지 목록 — `linux/packages.txt`

"내가 고른 것" 만 적는다. CachyOS 설치 프로그램의 기본 패키지와 의존성으로 딸려 오는 것은 적지 않는다.
줄마다 왜 깔았는지 주석이 있다. 새로 깔면 여기에 한 줄 추가 — 그래야 다음 설치에서도 따라온다.
(목록은 `/var/log/pacman.log` 의 직접 설치 이력에서 뽑았다: `grep "Running 'pacman -S" /var/log/pacman.log`)

- pacman 외 설치: JDK 는 sdkman(§3), jdtls 는 mason 이 넣는다
- 지운 것과 이유: `firefox`(zen) · `alacritty`(foot · ghostty) · `qt5-graphicaleffects` 와 Qt5 일체 · `qt6-multimedia-gstreamer`(아래)

### 10-2. 로그인 · 잠금 화면 — qylock

[Darkkal44/qylock](https://github.com/Darkkal44/qylock) 의 `enfield` 테마. **둘은 다른 프로그램이 같은 테마를 띄우는 것**이다.

|             | 프로그램                                                | 위치                                                                      |
| ----------- | ------------------------------------------------------- | ------------------------------------------------------------------------- |
| 로그인 화면 | SDDM (Qt6 greeter)                                      | 테마 `/usr/share/sddm/themes/enfield`, 지정 `/etc/sddm.conf.d/theme.conf` |
| 잠금 화면   | quickshell (`WlSessionLock`) + qylock 의 SDDM 흉내 shim | `~/.local/share/quickshell-lockscreen/lock.sh`                            |
| 원본        | qylock clone                                            | `~/.local/share/qylock` (잠금 화면의 `themes_link` 가 여기를 가리킨다)    |

필요한 패키지 (`packages.txt` 의 "잠금 · 로그인 화면"):

- `qt6-multimedia` + `qt6-multimedia-ffmpeg` — 배경 영상 `bg.mp4`. Qt 는 FFmpeg 엔진을 쓴다 (gstreamer 엔진 불필요)
- `qt6-5compat` — 테마가 `import Qt5Compat.GraphicalEffects` (블러 · 그림자)
- **Qt5 패키지는 필요 없다** — README 의 "Qt5 Legacy Mode"(`qt5.sh`, `qt5-graphicaleffects`)는 Qt5 SDDM 을 쓰는 배포판용. Arch 의 SDDM 은 Qt6

qylock 의 `sddm.sh` · `quickshell.sh` 는 테마를 고르는 대화형 스크립트라 `setup.sh` 는 부르지 않고 같은 일을 직접 한다:
테마 폴더 복사 + `theme.conf`, 잠금 화면 폴더 복사 + `themes_link` + `lock.sh` 에 테마 고정. 그리고 **패치**를 적용한다.

**패치 — [linux/qylock/lockscreen-pam-hang.patch](linux/qylock/lockscreen-pam-hang.patch)**: 원본은 빈 칸에서 Enter 를 누르면
PAM 이 "Password:" 를 물은 채 멈추고, 이후 어떤 비밀번호도 받지 않는다(재부팅해야 했다). 덮개를 열고 화면을 깨우려 Enter 를
누르는 습관에서 생긴다. 빈 Enter 를 무시하고, 대기 중인 PAM 이 있으면 그 세션에 답하게 고쳤다. 원리는 REFACTOR Phase 9.
qylock 을 다시 설치(`quickshell.sh`)하면 패치가 사라지므로 `setup.sh qylock` 을 다시 돌릴 것.

### 10-3. DMS 와 잠금 연동

DMS 는 자체 잠금 화면 대신 외부 명령을 쓰게 할 수 있다. 둘 다 `settings.json` 에 있어 `restore` 로 함께 돌아온다.

| DMS 설정 (Settings → Power) | 값                                             | 효과                                                                                         |
| --------------------------- | ---------------------------------------------- | -------------------------------------------------------------------------------------------- |
| Custom Power Actions → Lock | `~/.local/share/quickshell-lockscreen/lock.sh` | DMS 가 잠글 일이 생기면 qylock 을 띄운다                                                     |
| Lock before suspend         | 켬                                             | **덮개만 닫아도** 잠긴다 (logind 의 sleep delay inhibitor 로 확인: `systemd-inhibit --list`) |

- 단축키 Ctrl+Cmd+Q(`Mod+Ctrl+Q`)는 `dms ipc call lock lock` — `lock.sh` 를 직접 부르면 DMS 가 모르고 자기 잠금을 또 시도해
  niri 가 "refusing lock as already locked" 로 거절하던 경합이 생긴다. DMS 를 거치면 한 번만 뜬다
- 덮개를 닫으면 영상 로딩(약 2초) 때문에 잠금 화면이 조금 늦게 뜬다 — 정상

### 10-4. 앱들이 DMS 색을 따라가는 방법

DMS 는 배경화면 · 라이트/다크가 바뀔 때마다 matugen 으로 Material3 색을 뽑고, 앱마다 색 파일을 만든다.
저장소는 그 파일을 **참조만** 한다 (색 자체는 담지 않는다).

| 앱                      | 방법                                                                                                                                                                |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| foot                    | `foot.ini` 가 DMS 생성 `~/.config/foot/dank-colors.ini` 를 `include`                                                                                                |
| ghostty                 | `theme = dankcolors` (DMS 생성 `~/.config/ghostty/themes/dankcolors`)                                                                                               |
| fastfetch · fish 인사말 | 터미널 16색 번호만 쓴다 → 위 터미널 팔레트를 그대로 따라감                                                                                                          |
| **btop**                | DMS 가 안 만들어 주므로 **matugen 사용자 템플릿**: `linux/matugen/templates/btop.theme` → `~/.config/btop/themes/dank.theme`, `btop.conf` 의 `color_theme = "dank"` |
| ghostty 탭 바           | 같은 방식: `linux/matugen/templates/ghostty-tabs.css` → `~/.config/ghostty/tabs.css` (터미널 배경색 · 78% 를 탭 바에도 깔아 이어지게)                               |
| kime 트레이 아이콘      | 같은 방식: `linux/matugen/templates/kime.yaml` → `~/.config/kime/config.yaml` (다크면 White, 라이트면 Black). post_hook 이 색이 바뀌었을 때만 kime 을 재시작        |
| nvim                    | tokyonight day/night 를 터미널 배경 밝기로 고른다 (README)                                                                                                          |

**matugen 사용자 템플릿** (`linux/matugen` → `~/.config/matugen` 링크): DMS 설정 Theme → _Run User Templates_(기본 켜짐)이면
DMS 가 색을 뽑을 때 `~/.config/matugen/config.toml` 의 템플릿도 함께 돌린다. 템플릿에선 Material3 색 `{{colors.<역할>.default.hex}}`
과 DMS 의 터미널 16색 `{{dank16.colorN.default.hex}}` 를 쓸 수 있다. 다른 앱도 같은 식으로 추가하면 된다.

- ⚠️ `config.toml` 에는 **빈 `[templates]` 줄이 반드시** 있어야 하고, 그 줄보다 위에 같은 글자를 쓰면 안 된다 (주석 포함).
  DMS 가 그 글자가 처음 나오는 곳부터 잘라 붙이기 때문 — 어기면 TOML 오류로 **DMS 의 색 생성 전체가 실패**한다
  (`journalctl --user | grep -i matugen` 로 확인). 파일 머리 주석에 이유를 적어 뒀다
- 바로 다시 만들어 보려면: `dms ipc call theme toggle` 두 번 (다크 ↔ 라이트 왕복)

### 10-5. 잠금 화면에서 맞는 비밀번호가 거부될 때

CachyOS 기본 `pam_faillock` 은 **3번 틀리면 10분간** 계정을 잠근다. 그동안은 맞는 비밀번호도 `access denied` 이고 sudo 도 막힌다.

```bash
faillock --user $USER     # 실패 기록 확인 (Valid V 가 3개면 잠긴 상태)
```

10분 기다리면 풀린다. 횟수 · 시간은 `/etc/security/faillock.conf` 의 `deny` · `unlock_time` (기본값 유지 중).
틀린 적이 없는데 안 풀리면 위의 PAM 멈춤 — 패치가 적용됐는지 `grep -c 'dotfiles patch' ~/.local/share/quickshell-lockscreen/shim/SddmShim.qml`.

## 11. 셸 도구 관리 — fisher · sdkman

둘 다 pacman 이 아니라 **자기 설치 스크립트**로 깔리고, 저장소엔 "무엇을 깔지" 만 둔다.
설치는 linux 면 `linux/setup.sh shell`, mac 이면 아래 명령을 직접.

### fisher — fish 플러그인 매니저

목록은 `fish_plugins` 한 파일 (`fish/{mac,linux}/fish_plugins` → `~/.config/fish/fish_plugins` 심링크).
fisher 가 설치 · 삭제할 때 이 파일을 고쳐 쓰는데, 심링크 너머 저장소 파일이 바뀐다 → `git diff` 로 보이고 커밋하면 된다.
플러그인이 만드는 `conf.d/` · `functions/` · `completions/` 는 머신 상태라 저장소에 없다.

```fish
# 처음 설치 — fish_plugins 에 fisher 자신도 있어서 update 한 번이면 목록 전체가 깔린다
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update

fisher list                       # 설치된 것
fisher install <user/repo>        # 추가 (fish_plugins 에 한 줄 추가됨 → 커밋)
fisher remove <user/repo>         # 삭제 (fish_plugins 에서 빠짐 → 커밋)
fisher update                     # fish_plugins 에 맞춰 설치 · 갱신 · 정리
```

지금 쓰는 플러그인: `jorgebucaran/fisher`(자신), `reitzig/sdkman-for-fish`(아래 sdkman 을 fish 에서 쓰게 — `conf.d/sdk.fish` 가 초기화).
mac 쪽은 `@v1.4.0` 으로 버전 고정, linux 는 최신.

### sdkman — JDK 버전 관리

```bash
# 처음 설치 — rcupdate=false: bashrc · zshrc 를 고치지 않는다 (fish 는 sdkman-for-fish 가 초기화)
curl -s "https://get.sdkman.io?rcupdate=false" | bash
```

```fish
sdk list java                     # 설치 가능한 JDK (Identifier 열을 쓴다). > 는 사용 중, * 는 설치됨
sdk install java 21.0.12+1.1-tem  # 설치 (마지막에 default 로 할지 묻는다)
sdk default java <Identifier>     # 기본 JDK 바꾸기 — ~/.sdkman/candidates/java/current 링크가 바뀐다
sdk use java <Identifier>         # 이 셸에서만 잠깐
sdk current                       # 지금 쓰는 것
sdk uninstall java <Identifier>
sdk selfupdate                    # sdkman 자체 갱신
sdk flush tmp                     # 내려받은 zip 캐시 정리 (~/.sdkman/tmp, 2026-10-22 기준 324MB)
```

- 지금 linux: `21.0.12+1.1-tem` (Eclipse Temurin 21, 2026-10-22 교체 — 이전 `21.0.0.0-graal` 은 2023-09 빌드로 패치가 멈춰 있었다).
  버전을 바꾸면 `setup.sh` 의 `java_id` 도 같이 바꿀 것
- **다운로드가 `Download has failed` 로 끝나면**: sdkman 기본 설정이 다운로드를 10초에 끊는다(`sdkman_curl_max_time=10`).
  `sed -i 's/^sdkman_curl_max_time=.*/sdkman_curl_max_time=600/' ~/.sdkman/etc/config` (setup.sh 는 설치할 때만 늘려 쓴다)
- **맥에서 fish 를 열 때 `sdkman-path-helpers.sh: … ${candidate_name^^}: bad substitution`** 이 뜨면 sdkman 이 5.23.2 미만이다.
  sdkman-for-fish 는 그냥 `bash` 를 부르는데 맥의 `/bin/bash` 는 3.2 라 bash 4 문법을 모른다. 에러 자체보다
  **그 줄에서 초기화가 끊겨 PATH 에 sdkman 이 빠지는 게** 문제다 — `java` 가 맥 스텁 `/usr/bin/java` 로 잡힌다.
  `sdk selfupdate force` 로 5.23.2 이상(sdkman-cli #1518 수정)으로 올리면 된다. Homebrew bash 는 필요 없다
  (Intel 맥은 bottle 이 없어 의존성까지 소스 빌드가 된다). linux 는 bash 5 라 해당 없음
- **jdtls 는 JDK 21 이상**에서만 돈다. JDK 를 바꾼 뒤 nvim 을 새 fish 터미널에서 열어야 반영된다 (GUI 런처 ✘ — §3)
- sdkman 이 설치한 것은 `~/.sdkman` 한 곳에 모인다. 통째로 지우면 깨끗이 제거된다

## 12. 디스크 정리

맥의 Mole 같은 "분석 + 정리" 한 방 도구는 리눅스에 없다 (AUR `mole` 은 이름만 같은 SSH 터널 도구).
**분석은 `gdu`, 정리는 아래 명령**으로 나눠 한다. 2026-10-22 기준 `/` 111G 중 37G 사용.

### 어디가 큰지 보기

```bash
gdu ~            # 홈. 화살표로 들어가고 d 로 삭제, q 종료
sudo gdu /       # 시스템 전체 (권한 필요한 곳 포함)
df -h /          # 전체 여유
```

GUI 가 편하면 `baobab`(GNOME 디스크 사용량 분석기)을 깔아 쓴다 — 목록엔 안 넣었다.

### 자주 커지는 곳과 정리 명령

| 위치                    | 무엇                                | 정리                                                                                                          | 2026-10-22 크기 |
| ----------------------- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------- | --------------- |
| `/var/cache/pacman/pkg` | 받아 둔 예전 버전 패키지            | `sudo paccache -rk1` (설치본 1개만 남김, `pacman-contrib`) · 되돌릴 여유를 두려면 `-rk2`                      | 4.5G            |
| `~/.cache/paru`         | AUR 빌드 찌꺼기 (clone · 빌드 파일) | `paru -Sc` (pacman 캐시까지 묻는다 — 질문마다 y/n)                                                            | 849M            |
| `~/.sdkman/tmp`         | sdkman 이 받은 JDK zip              | `sdk flush tmp` (§11)                                                                                         | 324M            |
| systemd 저널            | 시스템 로그                         | `sudo journalctl --vacuum-size=200M`                                                                          | 49M             |
| `~/.cache` 전체         | 앱 캐시 (브라우저 · nvim · mason …) | `gdu ~/.cache` 로 보고 큰 것만. 통째로 지워도 앱이 다시 만들지만 첫 실행이 느려진다                           | 2.1G            |
| 안 쓰는 의존성          | 지운 프로그램이 남긴 패키지         | `pacman -Qdtq` 로 목록 확인 → `sudo pacman -Rns $(pacman -Qdtq)` (CachyOS fish 의 `cleanup` alias 가 같은 일) | —               |

- `bleachbit`(GUI)은 위 항목과 브라우저 캐시 등을 체크박스로 골라 지우는 도구다. 필요하면 `sudo pacman -S bleachbit`.
  root 로 실행하는 모드는 시스템 파일까지 건드리므로 항목을 확인하고 쓸 것
- 지우기 전에 늘 **목록부터** 본다: `paccache -dk1`(dry-run), `pacman -Qdtq`

## 13. 스크린샷 (맥 단축키와 비슷하게)

niri 단축키는 `linux/niri/dms/binds.kdl`에 있다. 맥의 ⌘⇧ 자리를 Alt+Shift로 옮겼다.
niri에서 비어 있던 조합이라 겹치는 것이 없다 (Alt+Shift는 창 전환 `Alt+Shift+Tab`만 쓴다).

| 키            | 동작                                         | 맥           |
| ------------- | -------------------------------------------- | ------------ |
| `Alt+Shift+3` | 전체 화면 (`dms screenshot full`)            | ⌘⇧3          |
| `Alt+Shift+4` | 영역 선택 (`dms screenshot region`)          | ⌘⇧4          |
| `Alt+Shift+5` | 포커스된 창 + 둥근 모서리, 그림자, 투명 여백 | ⌘⇧4 후 Space |

모두 `~/Pictures/Screenshots`에 저장되고 클립보드에도 복사된다.

창 캡처는 `linux/bin/screenshot-window` 스크립트가 한다 (`~/.local/bin`에 링크).
DMS가 창을 PNG로 넘겨주면 ImageMagick으로 모서리를 깎고 그림자를 넣는다. 모서리 크기, 그림자, 여백은 스크립트 맨 위 변수로 바꾼다.

- 필요한 패키지: `imagemagick`, `wl-clipboard`, `libnotify` (`packages.txt`에 있다)
- 새로 설치할 때는 `setup.sh`가 패키지 설치, 스크립트 링크, 단축키(binds.kdl 복원)를 모두 한다
- 꾸미기나 화살표 넣기가 필요하면 Gradia(`pacman -S gradia`)로 저장된 이미지를 연다. 지금은 깔지 않았다
