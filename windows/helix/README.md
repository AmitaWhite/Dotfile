# Windows(파견지) Helix 설정 가이드

회사 Windows PC에서 **가볍게** 쓰기 위한 설정입니다. 편집, 화면 분할과 이동, LSP, 정의로 이동까지만 Helix로 하고, 디버깅, 테스트, DB, MyBatis XML 탐색은 VS Code로 합니다.

- 대상 프로젝트: React(tsx, Vite) + Spring Boot(Java 17, Gradle, Lombok, MyBatis)
- 파일: [config.toml](config.toml), [languages.toml](languages.toml) → `%APPDATA%\helix\`에 둡니다.
- 아래 명령은 전부 **PowerShell**에서 실행합니다. 블록 단위로 복사해서 붙여 넣으면 됩니다.
- 각 단계 끝의 **✅ 확인**이 통과하면 다음 단계로 넘어갑니다. 막히면 그 단계의 에러 메시지를 보면 됩니다.

Java 쪽 조각은 세 개입니다. 전부 **공백 없는 `C:\tools`** 아래에 둡니다.

| 조각       | 역할                               | 위치                  |
| ---------- | ---------------------------------- | --------------------- |
| jdtls      | Java 분석기                        | `C:\tools\jdtls`      |
| JDK 21     | jdtls를 실행하는 엔진 (jdtls 전용) | `C:\tools\jdk-21`     |
| lombok.jar | Lombok 코드를 jdtls가 이해하게 함  | `C:\tools\lombok.jar` |

- 기존 `JAVA_HOME`(JDK 17)은 **건드리지 않습니다.** 회사 빌드는 계속 17을 씁니다.
- Python은 필요 없습니다. jdtls에 들어 있는 Python 시동 스크립트는 Windows에서 경로를 제대로 넘기지 못해 `Unable to access jarfile`이 났기 때문에, java.exe로 직접 실행합니다.
- `C:\`에 폴더를 만들 수 없는 PC라면 `D:\tools`처럼 **공백과 한글이 없는** 다른 경로를 쓰고, 아래의 `C:\tools`와 `C:/tools`를 전부 그 경로로 바꿉니다.

---

## 0단계: 설정 파일 넣기 (TS까지)

```powershell
mkdir $env:APPDATA\helix -Force
notepad $env:APPDATA\helix\config.toml
```

[config.toml](config.toml) 내용을 붙여 넣고 저장합니다.

```powershell
notepad $env:APPDATA\helix\languages.toml
```

[languages.toml](languages.toml)에서 **`# ---- 백엔드 (Java)` 줄 위까지만** 붙여 넣고 저장합니다. Java 부분은 4단계가 된 뒤에 붙입니다.

✅ 확인: `hx`가 오류 없이 켜지고 gruvbox-material 테마가 보입니다.

## 1단계: TypeScript LSP (이미 했다면 건너뛰기)

```powershell
npm install -g typescript typescript-language-server
hx --health tsx
```

✅ 확인: `typescript-language-server`에 ✓가 뜹니다. 프론트 폴더에서 `.tsx` 파일을 열고 `gd`로 정의 이동이 됩니다.

> `@/...` import에서 `gd`가 안 되면 `tsconfig.json`이나 `tsconfig.app.json`의 `compilerOptions.paths`에 `"@/*": ["src/*"]`가 있는지 확인하세요. `vite.config.ts`에만 있으면 LSP는 그 별칭을 모릅니다.

---

## 2단계: JDK 21과 jdtls를 `C:\tools`에 풀기

> **예전 가이드대로 `%USERPROFILE%\tools`에 이미 풀어 두었다면** 다시 받지 말고 옮기기만 합니다. 없는 항목은 에러가 나도 무시하면 됩니다.
>
> ```powershell
> mkdir C:\tools -Force
> Move-Item $env:USERPROFILE\tools\jdtls C:\tools\jdtls
> Move-Item $env:USERPROFILE\tools\jdk-21 C:\tools\jdk-21
> Move-Item $env:USERPROFILE\tools\lombok.jar C:\tools\lombok.jar
> ```
>
> 옮겼으면 아래 확인으로 건너뜁니다.

1. **JDK 21**: Microsoft Build of OpenJDK나 Temurin(adoptium.net)에서 **Windows x64 zip**을 받습니다. 설치 프로그램(msi)이 아니라 zip입니다.
2. **jdtls**: `download.eclipse.org/jdtls/milestones/`에서 최신 버전 폴더로 들어가 `jdt-language-server-*.tar.gz`를 받습니다.

받은 파일이 `다운로드` 폴더에 있다고 할 때:

```powershell
mkdir C:\tools -Force
Expand-Archive (Get-Item $env:USERPROFILE\Downloads\*jdk*21*.zip).FullName -DestinationPath C:\tools
Get-ChildItem C:\tools
```

`jdk-21.0.x+y` 같은 폴더가 생깁니다. **이름을 `jdk-21`로 바꿉니다.**

```powershell
Rename-Item "C:\tools\<풀린 폴더 이름>" jdk-21
```

jdtls는 tar.gz입니다. Windows 10 이상에는 `tar`가 기본으로 들어 있습니다.

```powershell
mkdir C:\tools\jdtls -Force
tar -xzf (Get-Item $env:USERPROFILE\Downloads\jdt-language-server-*.tar.gz).FullName -C C:\tools\jdtls
```

✅ 확인:

```powershell
& C:\tools\jdk-21\bin\java.exe -version
Get-ChildItem C:\tools\jdtls\plugins\org.eclipse.equinox.launcher_*.jar | Select-Object Name, Length
```

첫 줄은 `21.x`를 출력하고, 둘째 줄은 jar 파일 하나를 보여 줍니다(Length가 0이 아니어야 합니다). **이 jar 파일 이름(Name)은 5단계에서 씁니다.**

## 3단계: Lombok jar 준비

Gradle 캐시에 이미 있을 가능성이 높습니다.

```powershell
Get-ChildItem $env:USERPROFILE\.gradle\caches\modules-2\files-2.1\org.projectlombok\lombok -Recurse -Filter "lombok-*.jar" | Where-Object Name -notmatch "sources|javadoc" | Select-Object FullName
```

나온 파일 중 하나(되도록 프로젝트 `build.gradle`과 같은 버전)를 **버전 없는 이름으로** 복사합니다.

```powershell
Copy-Item "<위에서 나온 lombok-x.y.z.jar 전체 경로>" C:\tools\lombok.jar
```

아무것도 안 나오면 projectlombok.org에서 `lombok.jar`를 받아 `C:\tools`에 둡니다.

✅ 확인: `Test-Path C:\tools\lombok.jar` → `True`

## 4단계: Helix 없이 jdtls만 띄워 보기 (가장 중요)

아래 블록을 **통째로** 붙여 넣습니다. PowerShell은 `-Declipse.application=...`처럼 점이 들어간 인자를 잘라 버리는 버릇이 있어서, 인자를 배열에 따옴표로 담아 넘깁니다.

```powershell
$launcher = (Get-Item C:\tools\jdtls\plugins\org.eclipse.equinox.launcher_*.jar).FullName
$jdtlsArgs = @(
  "-Declipse.application=org.eclipse.jdt.ls.core.id1",
  "-Dosgi.bundles.defaultStartLevel=4",
  "-Declipse.product=org.eclipse.jdt.ls.core.product",
  "-Xmx2g",
  "--add-modules=ALL-SYSTEM",
  "--add-opens", "java.base/java.util=ALL-UNNAMED",
  "--add-opens", "java.base/java.lang=ALL-UNNAMED",
  "-javaagent:C:\tools\lombok.jar",
  "-jar", $launcher,
  "-configuration", "C:\tools\jdtls\config_win",
  "-data", "C:\tools\jdtls-data"
)
& C:\tools\jdk-21\bin\java.exe @jdtlsArgs
```

- **에러 없이 멈춰서 기다리면 성공입니다.** Helix의 요청을 기다리는 상태입니다. `Ctrl+C`로 끕니다.
- `Unable to access jarfile`이 또 나오면 2단계의 jar 확인(Length)을 다시 봅니다. 0이면 회사 보안 프로그램이 jar를 막은 것입니다.
- 시스템의 `JAVA_HOME`(17)은 바뀌지 않습니다. java.exe를 전체 경로로 실행했기 때문입니다.

✅ 확인: 에러 없이 대기 상태가 됩니다.

## 5단계: Helix에 Java 연결

먼저 바꿔 넣을 값 두 개를 확인합니다.

```powershell
(Get-Item C:\tools\jdtls\plugins\org.eclipse.equinox.launcher_*.jar).Name   # <launcher 파일 이름>
$env:JAVA_HOME                                                              # <JDK 17 경로>
```

```powershell
notepad $env:APPDATA\helix\languages.toml
```

[languages.toml](languages.toml)의 **`# ---- 백엔드 (Java)` 아래 부분**을 파일 끝에 붙이고 두 곳을 고칩니다.

- `<launcher 파일 이름>` → 위 첫 줄의 결과 (예: `org.eclipse.equinox.launcher_1.x.y.v2026....jar`)
- `<JDK 17 경로>` → 위 둘째 줄의 결과. **`\`를 `/`로** 바꿔서 씁니다 (예: `C:/Program Files/Java/jdk-17`)

✅ 확인:

```powershell
hx --health java
```

`jdtls`에 ✓가 뜹니다.

## 6단계: 프로젝트에서 써 보기

먼저 터미널에서 컴파일이 되는지 봅니다. 이게 되면 jdtls도 거의 됩니다.

```powershell
cd <백엔드 프로젝트 폴더>
.\gradlew compileJava
```

그다음 **`build.gradle`이 있는 폴더에서** Helix를 켭니다.

```powershell
hx src\main\java
```

- **처음 열 때는 프로젝트를 불러오느라 몇 분 걸립니다.** 하단 상태줄에 진행 상황이 보입니다.
- 다 불러온 뒤 클래스 이름 위에서 `gd`가 되면 성공입니다.
- 안 되면 Helix 안에서 `:log-open`으로 로그를 봅니다.
- 다른 프로젝트로 바꿨는데 이상하면 Helix를 끄고 `C:\tools\jdtls-data` 폴더를 지운 뒤 다시 엽니다.

✅ 확인: `gd`로 정의 이동, `space s`로 메서드 목록이 나옵니다. Lombok getter를 쓰는 줄에 빨간 줄이 없습니다.

---

## 자주 쓰는 키

| 하는 일                           | 키                    |
| --------------------------------- | --------------------- |
| 세로 / 가로 분할                  | `C-w v` / `C-w s`     |
| 분할 창 이동                      | `C-w h/j/k/l`         |
| 분할 창 닫기                      | `C-w q`               |
| 파일 찾기 / 전체 grep             | `space f` / `space /` |
| 열린 버퍼 목록                    | `space b`             |
| 정의 / 참조 / 구현으로 이동       | `gd` / `gr` / `gi`    |
| 이전 위치로 돌아가기              | `C-o`                 |
| 파일 안 심볼 / 프로젝트 전체 심볼 | `space s` / `space S` |
| 진단(에러) 목록                   | `space d`             |
| 이름 바꾸기 / 코드 액션           | `space r` / `space a` |
| 포맷 (직접 실행할 때만)           | `:format`             |
| 문서 보기 (hover)                 | `space k`             |

## 알려진 한계

- **MyBatis**: Mapper 인터페이스에서 XML 쿼리로 바로 가는 기능은 없습니다. `space /`로 메서드 이름을 grep하거나 VS Code를 씁니다.
- **QueryDSL 및 MapStruct**: 생성 코드(Q클래스 등)를 jdtls가 못 찾으면 그 줄만 빨간 줄이 뜹니다. `.\gradlew compileJava`를 한 번 돌린 뒤 Helix에서 `:lsp-restart`를 실행해 보세요. 그래도 남으면 감수하거나 그 작업만 VS Code로 합니다.
- **포맷**: 팀 표준(ESLint, biome, Prettier 중 무엇인지)이 확인될 때까지 자동 포맷은 꺼 둡니다. `.vscode/settings.json`의 `editor.defaultFormatter`, `package.json`의 `lint-staged` 항목을 보면 팀 표준을 알 수 있습니다.
- **디버깅과 테스트**: VS Code를 씁니다.
