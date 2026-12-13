# 웹 출시 마감 구현 계획

작성일: 2026-12-13
목표: Coin Rush를 GitHub Pages에 공개할 수 있는 **프로덕션 웹 빌드**로 마감한다.

## 배경

- Godot 4.8 Web export(Compatibility/WebGL2, no-threads) 빌드는 이미 성공했다.
- 하지만 빌드에 개발용 Godot AI 애드온과 사용하지 않는 스타터 에셋이 포함되어 있었다.
- 기본 HTML 셸은 Godot 기본 로딩 화면이라 게임 분위기와 맞지 않는다.
- 사운드는 전체 켜기/끄기만 있었고, 볼륨/전체화면 설정이 없었다.
- 실제 공개 호스팅이 아직 없었다.

## 작업 1 — 프로덕션 웹 빌드 정리

### 목표
- 개발 도구와 미사용 에셋을 빌드에서 제외한다.
- 빌드를 한 번에 재현할 수 있는 스크립트를 만든다.

### 구현
- `export_presets.cfg`
  - `exclude_filter`에 `addons/*`, 미사용 스타터 팩, `docs/*`, `build/*` 추가
  - 커스텀 HTML 셸 지정
- `scripts/build_web.sh`
  - 빌드용 임시 프로젝트(`build/web-project/`)에 필요한 파일만 복사
  - `_mcp_game_helper` 오토로드를 빌드 사본에서 제거
  - Web export 실행 후 itch.io용 ZIP 생성
- 결과
  - PCK 17MB → 15MB
  - 빌드 전체 약 48MB → 46MB
  - ZIP 약 20MB → 19MB

## 작업 2 — 커스텀 로딩 화면 + WebGL 안내

### 목표
- 첫 로딩부터 게임 브랜드가 보이게 한다.
- WebGL2 미지원 브라우저에서 원인을 알 수 있게 한다.

### 구현
- `web/custom_shell.html`
  - `COIN RUSH` 타이틀, 한 줄 소개, 골드 진행 바
  - 다크 네이비/골드 테마
  - 모바일 폭 대응
  - WebGL2 감지 후 미지원 시 한국어 안내
  - 하단 크레딧 표시

## 작업 3 — 설정 패널

### 목표
- 마스터/음악/효과음 볼륨과 전체화면을 게임 안에서 조절한다.
- 설정은 저장되어 다음 실행에도 유지된다.

### 구현
- 오디오 버스: `Master` ← `Music`, `SFX` (`default_bus_layout.tres`)
- `scripts/audio.gd`: 효과음을 `SFX` 버스로 전송
- `scripts/music.gd`: 배경 음악을 `Music` 버스로 전송
- `scripts/game_state.gd`
  - `master_volume`, `music_volume`, `sfx_volume` 저장/복원
  - `set_volume()`, `is_fullscreen()`, `toggle_fullscreen()`
  - 웹에서는 `JavaScriptBridge`로 브라우저 전체화면 사용
- `scripts/title.gd`
  - `설정` 버튼과 패널
  - 볼륨 슬라이더 3개, 전체화면 토글, 닫기
  - 패널이 열려 있을 때 `Esc`로 닫기

## 작업 4 — 검증

- [x] 헤드리스 실행으로 타이틀/레벨 1 스크립트 오류 없음
- [x] 웹 빌드 성공, 46MB / ZIP 19MB
- [x] 브라우저에서 커스텀 로딩 화면 표시
- [x] 타이틀 → 설정 패널 → 볼륨 슬라이더/전체화면/닫기
- [x] 설정 후 새로고침해도 볼륨 유지
- [x] 설정 닫기 → 시작하기 → 레벨 1 진입
- [x] 타이틀/설정/인게임 스크린샷 확인
- [x] GitHub Pages 배포 및 실주소에서 타이틀/설정/게임 시작 확인
- [x] 배포 주소에서 볼륨 저장 유지 확인
- [ ] Safari/Firefox 교차 브라우저 확인 (배포 후)
- [ ] 모바일 실기기 확인 (배포 후)

## 작업 5 — GitHub Pages 배포

1. 로컬 프로젝트를 git 저장소로 초기화
2. 소스는 `main` 브랜치에 커밋/푸시
   - 빌드 산출물과 대용량 미사용 에셋은 제외
3. `build/web/` 내용을 `gh-pages` 브랜치로 배포
4. GitHub Pages를 `gh-pages` 루트로 설정
5. 배포 URL에서 타이틀/게임 시작/설정/저장 유지 확인

배포 완료: <https://wbmaker2.github.io/coin-rush/>
저장소: <https://github.com/WBmaker2/coin-rush>

## 파일 변경 요약

| 파일 | 변경 |
| --- | --- |
| `export_presets.cfg` | 빌드 제외 필터, 커스텀 셸 |
| `web/custom_shell.html` | 새 로딩 화면/WebGL 안내 |
| `scripts/build_web.sh` | 재현 가능한 웹 빌드 + ZIP |
| `default_bus_layout.tres` | Music/SFX 버스 |
| `scripts/game_state.gd` | 볼륨 저장, 전체화면, 웹 분기 |
| `scripts/title.gd` | 설정 패널 |
| `scripts/audio.gd`, `scripts/music.gd` | 버스 연결 |
| `docs/*` | 계획/빌드/업데이트 내역 |

## 유지보수

- 빌드: `./scripts/build_web.sh`
- 로컬 확인: `build/web`에서 `python3 -m http.server 8090`
- 배포: `main` 푸시 후 `gh-pages` 갱신
- 새 에셋을 추가하면 `scripts/build_web.sh`의 제외 목록과 `export_presets.cfg`를 함께 확인한다.
