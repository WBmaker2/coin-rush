# Coin Rush

코인을 모으고 깃발에 도착하는 3D 타임어택 플랫포머입니다.

**웹에서 플레이: <https://wbmaker2.github.io/coin-rush/>**

![Coin Rush 타이틀](docs/screenshots/title.png)

## 게임 소개

- **레벨 1 — 햇살 하늘정원**: 3분, 튜토리얼 순환 코스
- **레벨 2 — 노을 폐허**: 4분, 부서진 다리·이동 발판·낙하 발판
- **레벨 3 — 별빛 성채**: 5분, 나선 상승·열쇠·잠긴 문
- **레벨 4 — 바람의 고원**: 5분, 바람 구간·이동 발판
- **레벨 5 — 무너지는 성벽**: 5분, 붕괴 발판·이동 발판
- 레벨마다 코인 14개를 모아 깃발 골 지점에 도착하면 클리어
- 클리어 시간에 따라 별 1~3개, 다음 레벨 해금
- 최고 기록/별점/설정은 자동 저장
- 최고 기록 고스트와의 재대결
- 모바일 가상 조이스틱/점프 버튼/카메라 드래그
- 일시정지 설정, 카메라 감도, 키 리바인딩
- 업적 9개, 로컬 리더보드, 플레이 테스트 로그

![Coin Rush 플레이](docs/screenshots/gameplay.png)

![모바일 터치 조작](docs/screenshots/touch-controls.png)

![업적](docs/screenshots/achievements.png)

## 실행

- Godot 4.8에서 `project.godot`을 열고 `F5`
- 웹 빌드: `build/web/` (로컬 HTTP 서버 필요)
- itch.io 업로드용 ZIP: `build/coin-rush-web.zip`

## 웹 빌드

```bash
./scripts/build_web.sh
```

`build/web/`에 Web(WebGL2, no-threads) 빌드와 업로드용 ZIP이 생성됩니다.
현재 빌드는 약 40MB, ZIP은 약 12MB입니다.
`main` 브랜치에 푸시하면 GitHub Actions가 자동으로 빌드해 `gh-pages`에 배포합니다.

자세한 내용은 [`docs/WEB_BUILD.md`](docs/WEB_BUILD.md)를 참고하세요.

## 문서

- [`docs/COIN_RUSH.md`](docs/COIN_RUSH.md) — 규칙, 조작, 구현 구조
- [`docs/LEADERBOARD.md`](docs/LEADERBOARD.md) — 로컬/온라인 리더보드 연동
- [`docs/LEVEL_DESIGN.md`](docs/LEVEL_DESIGN.md) — 레벨별 동선과 설계 기준
- [`docs/PLAYTEST.md`](docs/PLAYTEST.md) — 플레이테스트 체크리스트
- [`docs/QA_CHECKLIST.md`](docs/QA_CHECKLIST.md) — 브라우저/기기 QA
- [`docs/CLEANUP.md`](docs/CLEANUP.md) — 사용하지 않는 에셋 정리 기록
- [`docs/NEXT_PHASE_PLAN.md`](docs/NEXT_PHASE_PLAN.md) — 터치/고스트/레벨 4 계획
- [`docs/NEXT_PHASE_2_PLAN.md`](docs/NEXT_PHASE_2_PLAN.md) — 플레이 로그/설정/업적/레벨 5 계획
- [`docs/ROADMAP.md`](docs/ROADMAP.md) — 완료/예정 기능
- [`docs/PRODUCTION_PLAN.md`](docs/PRODUCTION_PLAN.md) — 웹 출시 마감 계획
- [`docs/WEB_BUILD.md`](docs/WEB_BUILD.md) — 웹 빌드/배포
- [`docs/UPDATELOG.md`](docs/UPDATELOG.md) — 업데이트 내역

## 크레딧

- 원본 프로젝트: Kenney [Starter Kit 3D Platformer](https://kenney.nl/assets/starter-kit-3d-platformer) (MIT License, 2026 Kenney)
- 2D 스프라이트, 3D 모델, 사운드: Kenney (CC0)
- UI 폰트: Noto Sans KR (SIL Open Font License), Lilita One (SIL Open Font License)
- 엔진: Godot 4.8

Kenney Starter Kit의 MIT 라이선스 전문은 아래와 같습니다.

```text
MIT License

Copyright (c) 2026 Kenney

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

에셋(2D 스프라이트, 3D 모델, 사운드)은 [CC0](https://creativecommons.org/publicdomain/zero/1.0/) 라이선스입니다.
