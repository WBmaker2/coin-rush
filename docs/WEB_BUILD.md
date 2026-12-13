# 웹 빌드 및 배포

Coin Rush는 **Godot 4.8 Web export**로 웹 게임을 빌드합니다. GDScript 기반이라 웹과 호환되며, WebGL2를 쓰는 **Compatibility 렌더러**와 **no-threads** 템플릿을 사용합니다.

## 준비된 것

- Godot 4.8 Web export template 설치
  - `~/Library/Application Support/Godot/export_templates/4.8.stable/`
- Web 프리셋: `export_presets.cfg`
  - `variant/thread_support=false` → SharedArrayBuffer/COOP/COEP 불필요
  - `renderer/rendering_method.web="gl_compatibility"`
  - `html/custom_html_shell="res://web/custom_shell.html"`
- 빌드 결과: `build/web/`
- itch.io 업로드용 ZIP: `build/coin-rush-web.zip`

## 빌드

```bash
cd "/Volumes/ External Drive 256G/Dev2/godot/coin-rush"
./scripts/build_web.sh
```

이 스크립트가 하는 일:

1. `build/web-project/`에 필요한 파일만 복사
   - 제외: `addons/`, `Documentation/`, `docs/`, `tools/`, `.github/`, `build/`
2. 빌드 사본에서 개발용 `_mcp_game_helper` 오토로드 제거
3. `build/web/index.html`로 Web export
4. `build/coin-rush-web.zip` 생성

### 결과 크기

| 파일 | 크기 |
| --- | --- |
| `index.wasm` | 약 31MB |
| `index.pck` | 약 8.8MB |
| `build/web/` 전체 | 약 40MB |
| `coin-rush-web.zip` | 약 12MB |

### 폰트 서브셋

전체 Noto Sans KR(9.93MB) 대신 사용 글자만 담은 서브셋(약 80KB)을 사용합니다. 원본은 `tools/font-source/NotoSansKR.ttf`에 있습니다.

```bash
# fonttools가 필요합니다
python3 tools/subset_font.py
```

새 문구를 추가한 뒤에는 서브셋을 다시 생성해야 합니다. 원본 폰트는 `tools/`와 함께 빌드에서 제외됩니다.

## 로딩 화면

`web/custom_shell.html`을 사용합니다.

- `COIN RUSH` 타이틀과 골드 진행 바
- 다크 네이비/골드 테마
- WebGL2 미지원 시 한국어 안내
- 하단에 에셋/엔진 크레딧

## 로컬 테스트

```bash
cd build/web
python3 -m http.server 8090 --bind 127.0.0.1
```

브라우저에서 `http://127.0.0.1:8090/`을 엽니다.
`file://`로 열면 동작하지 않습니다.

확인한 것:

- 커스텀 로딩 화면
- 타이틀 화면과 설정 패널(4개 레벨)
- 볼륨/터치/고스트 설정 저장
- `시작하기` → 레벨 1 3D 씬
- HUD/타이머/목표/튜토리얼 안내
- 모바일 터치 조작과 가로 회전 안내
- `Esc` 일시정지 메뉴
- 로컬 캐시를 비운 첫 로딩: 약 452ms (개발 머신 localhost 기준)
- 배포 주소 캐시 비운 첫 로딩: 약 2.3초 (GitHub Pages, 개발 환경 기준)
- 레벨 2/3/4 진입과 바람/고스트 동작

## GitHub Pages 배포

- 저장소: <https://github.com/WBmaker2/coin-rush>
- 배포 주소: <https://wbmaker2.github.io/coin-rush/>
- `main`: 게임 소스
- `gh-pages`: `build/web/`의 빌드 산출물

### 자동 배포

`main` 브랜치에 푸시하면 `.github/workflows/deploy.yml`이 자동으로 실행됩니다.

1. Ubuntu 러너에 Godot 4.8과 Web export template 설치(캐시)
2. `./scripts/build_web.sh` 실행
3. `peaceiris/actions-gh-pages`로 `build/web`을 `gh-pages`에 배포

Actions 실행 기록은 저장소의 **Actions → Deploy Web**에서 확인할 수 있습니다.

### 수동 배포(비상용)

```bash
cd "/Volumes/ External Drive 256G/Dev2/godot/coin-rush"
./scripts/build_web.sh

rm -rf /tmp/coin-rush-pages
mkdir -p /tmp/coin-rush-pages
cp -R build/web/. /tmp/coin-rush-pages/
touch /tmp/coin-rush-pages/.nojekyll

cd /tmp/coin-rush-pages
git init -b gh-pages
git add -A
git commit -m "Deploy web build"
git remote add origin https://github.com/WBmaker2/coin-rush.git
git push -f origin gh-pages
```

GitHub Pages는 `gh-pages` 루트를 그대로 정적 호스팅합니다.
`.wasm`은 `application/wasm`으로 제공되며, no-threads 빌드라 별도 서버 헤더가 필요 없습니다.

## 다른 호스팅

### itch.io
1. `build/coin-rush-web.zip`을 HTML5 게임으로 업로드
2. ZIP 루트에 `index.html`이 있는지 확인
3. Embed/Fullscreen 옵션 설정

### Netlify / Vercel
- Publish directory: `build/web`
- 별도 서버 설정 없이 정적 배포 가능

## 주의사항

- 첫 로딩은 네트워크에 따라 몇 초 걸릴 수 있습니다.
- 브라우저 정책상 배경 음악은 첫 클릭 이후 재생됩니다.
- 전체화면은 브라우저 권한이 필요합니다. 차단되면 주소창의 전체화면 버튼을 사용하세요.
- 저장 데이터(최고 기록/별점/해금/볼륨/터치/고스트)는 브라우저 로컬 저장소에 보관됩니다.
- 고스트 기록도 브라우저 로컬 저장소에 보관되며, 저장 데이터를 지우면 함께 사라집니다.
- Godot AI 에디터 플러그인은 개발용이며 프로덕션 빌드에서 제외됩니다.

## 아직 하지 않은 것

- Safari/Firefox 교차 브라우저 QA
- 모바일 실기기 QA(터치 조작은 데스크톱 브라우저 터치 에뮬레이션으로 확인)
- Lighthouse/저사양 기기 성능 측정
- 온라인 리더보드
