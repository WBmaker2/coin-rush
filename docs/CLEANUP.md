# 에셋 정리 기록

날짜: 2026-12-13

## 결과

- 정리 전 프로젝트 폴더: 약 **311MB**
- 1차 정리 후: 약 **177MB** (빌드 web 40MB, `.godot` 캐시 89MB 포함)
- `.godot` 삭제·재임포트 후: 약 **126MB** (빌드 68MB, `.godot` 22MB 포함)
- 빌드 임시 폴더까지 삭제한 현재: 약 **110MB**
- 삭제한 용량: 약 **119MB**
- 게임 빌드 결과는 그대로입니다.
  - PCK 약 8.8MB
  - 빌드 전체 약 40MB
  - ZIP 약 12MB

## 백업

삭제 전 전체 소스 백업을 프로젝트 밖에 보관했습니다.

- 파일: `/Volumes/ External Drive 256G/Dev2/godot/coin-rush-backup-2026-12-13-pre-cleanup.zip`
- 크기: 약 96MB
- 포함: 소스, 사용/미사용 에셋, 문서, 설정
- 제외: `.godot/`, `build/`, `.git/`

복구:

```bash
cd "/Volumes/ External Drive 256G/Dev2/godot"
unzip "coin-rush-backup-2026-12-13-pre-cleanup.zip"
```

## 삭제한 항목

| 항목 | 크기 | 이유 |
| --- | --- | --- |
| `spritesheets/` | 56MB | 사용하지 않는 2D 스타터 팩 |
| `spriteframes/` | 16MB | 사용하지 않는 SpriteFrames |
| `Admurin's Freebies/` | 11MB | 사용하지 않는 캐릭터/이펙트 팩 |
| `Characters/` | 9.6MB | 사용하지 않는 캐릭터 팩 |
| `Icons/` | 2.0MB | 사용하지 않는 아이콘 팩 |
| `Props/` | 1.6MB | 사용하지 않는 소품 팩 |
| `GUI/` | 1.3MB | 사용하지 않는 GUI 팩 |
| `Buildings/` | 1.2MB | 사용하지 않는 건물 팩 |
| `Tilesets/` | 940KB | 사용하지 않는 타일셋 |
| `tiles/` | 512KB | 사용하지 않는 타일 |
| `Tilemaps/` | 364KB | 사용하지 않는 타일맵 |
| `screenshots/` | 324KB | Kenney 샘플 스크린샷 |
| `vector/` | 52KB | 사용하지 않는 벡터 에셋 |
| `tilemap/` | 52KB | 사용하지 않는 타일맵 |
| `addons/rmsmartshape/` | 18MB | 비활성화된 미사용 에디터 플러그인 |
| `scenes/Super_Retro_World_Sample_Scene.tscn` | 6KB | 사용하지 않는 샘플 씬 |

## 남긴 항목

### 게임이 실제로 사용하는 에셋

- `models/` — 캐릭터, 발판, 깃발, 구름, 벽돌 모델
- `sprites/` — 코인, 그림자, 파티클, 스카이박스
- `sounds/` — 효과음, 배경 음악
- `fonts/` — Noto Sans KR 서브셋, Lilita One
- `meshes/` — `dust.res`, `brick.res` (플레이어/벽돌 파티클)
- `objects/` — 플레이어, 발판, 코인, 체크포인트, 열쇠/문, 바람 영역
- `scenes/` — 타이틀, 레벨 1~4, 환경
- `scripts/` — 게임 로직
- `web/` — 커스텀 웹 셸
- `addons/godot_ai/` — 개발용 Godot AI 플러그인
- `build/` — 생성된 웹 빌드

### 소스/문서/라이선스

- `tools/font-source/NotoSansKR.ttf` — 서브셋 폰트를 다시 만들기 위한 원본(빌드에서는 제외)
- `Documentation/` — 로컬 라이선스/README (게임 빌드와 git에는 포함하지 않음)
- 루트 라이선스 파일 — 에셋 라이선스 고지
- `docs/`, `tools/`, `.github/` — 문서와 개발 도구

## 확인한 것

- [x] `python3 tools/validate_levels.py` — 레벨 1~4 통과
- [x] 헤드리스 타이틀/레벨 4 실행 — 누락 에셋 오류 없음
- [x] `./scripts/build_web.sh` — 웹 빌드 성공
- [x] 빌드 크기 변화 없음(원래도 미사용 에셋은 빌드에서 제외)
- [x] `meshes/`가 실제로 사용되는데 git에서 무시되고 있던 문제 수정 → `meshes/brick.res`, `meshes/dust.res` 추적 시작
- [x] `.gitignore`, 빌드 스크립트, export preset에서 삭제된 경로 제거

## 재생성 가능한 캐시

- `.godot/`은 Godot의 임포트 캐시입니다. 2026-12-13에 90MB를 삭제하고 프로젝트를 다시 열어 22MB로 재생성했습니다.
- `build/web-project/`는 빌드 스크립트가 만드는 임시 복사본입니다. 삭제했고, 다음 빌드 때 다시 생성됩니다.

## 참고

- `Documentation/`은 라이선스/README 보존을 위해 로컬에 남겼습니다. 게임 빌드에는 포함되지 않습니다.
- `tools/font-source/NotoSansKR.ttf`는 게임에서 직접 쓰지 않지만 `tools/subset_font.py`의 원본입니다. 빌드에서는 제외됩니다.
- 새 에셋을 추가하면 `tools/validate_levels.py`와 `./scripts/build_web.sh`를 다시 실행하세요.
