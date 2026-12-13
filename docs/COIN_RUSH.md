# Coin Rush

코인을 모으고 깃발에 도착하는 3D 타임어택 플랫포머입니다.

- **레벨 1 — 햇살 하늘정원**: 3분, 튜토리얼 순환 코스
- **레벨 2 — 노을 폐허**: 4분, 부서진 다리·이동 발판·낙하 발판
- **레벨 3 — 별빛 성채**: 5분, 나선 상승·열쇠·잠긴 문
- 마지막 레벨을 클리어하면 `ALL CLEAR!`

## 레벨 구성

각 레벨은 서로 다른 동선을 사용합니다. 자세한 좌표와 설계 기준은 [`docs/LEVEL_DESIGN.md`](LEVEL_DESIGN.md)를 참고하세요.

- **햇살 하늘정원**: 시작 지점을 한 바퀴 도는 짧은 순환 코스. 더블 점프와 체크포인트를 익힙니다.
- **노을 폐허**: 서쪽으로 길게 뻗은 부서진 다리 코스. 이동 발판으로 넓은 틈을 건너고, 낙하 발판 지름길과 위험 오브젝트가 있습니다.
- **별빛 성채**: 0.75m씩 오르는 나선형 수직 코스. 3개의 체크포인트를 지나 열쇠를 얻고 잠긴 문을 열어 정상에 도착합니다.

## 게임 흐름

1. 타이틀 화면에서 `시작하기`, `레벨 선택`, 또는 `조작법`
2. 제한 시간 안에 코인 14개를 모두 모음
3. 3레벨은 열쇠를 찾아 잠긴 문을 열어야 함
4. 깃발 앞 골 지점에 들어가면 `CLEAR!`
5. 다음 레벨이 있으면 `다음 레벨` 버튼으로 이동
6. 마지막 레벨 클리어 시 `ALL CLEAR!`

## 규칙

- 코인 14개를 모두 모아야 골 지점이 열립니다.
- 이미 골 지점 안에 있는 상태에서 마지막 코인을 모아도 즉시 클리어됩니다.
- 제한 시간이 0이 되면 `TIME UP!`입니다. 골 지점에 있더라도 시간이 먼저 끝나면 패배입니다.
- 낙하 발판과 빨간 벽돌은 플레이어가 리스폰될 때 원래 상태로 복구됩니다.
- 체크포인트를 밟으면 그 위치가 리스폰 지점이 됩니다.
- 체크포인트 이후 떨어지거나 위험 오브젝트에 닿으면 마지막 체크포인트로 돌아갑니다. 코인과 남은 시간은 유지됩니다.
- 3레벨은 열쇠를 먼저 얻어야 문이 열립니다. 열쇠 없이 골 지점에 가면 클리어되지 않습니다.
- 클리어 시간에 따라 별 1~3개를 받습니다. 별점 기준은 레벨마다 다릅니다.
- 레벨을 클리어하면 다음 레벨이 해금됩니다.
- 레벨별 최고 기록/별점/해금 상태는 `user://coin_rush_save.cfg`에 저장됩니다.
- 사운드 설정(켜기/끄기, 마스터/음악/효과음 볼륨), 전체화면, 튜토리얼 표시 여부도 같은 파일에 저장됩니다.
- HUD의 화살표가 깃발 방향을 안내합니다.

## 조작

| 동작 | 키보드 | 게임패드 |
| --- | --- | --- |
| 이동 | WASD | 왼쪽 스틱 |
| 점프 / 더블 점프 | Space | 점프 버튼 |
| 카메라 좌우 회전 | ← 시계 반대 / → 시계 | 오른쪽 스틱 |
| 카메라 상하 | ↓ 아래 보기 / ↑ 위 보기 | 오른쪽 스틱 |
| 카메라 줌 | PageUp / PageDown | 트리거 계열 |
| 재시작 | R | Start |
| 일시정지 | Esc | - |

## 구현 파일

- `scripts/game_state.gd` (autoload `GameState`)
  - 레벨 목록, 레벨별 최고 기록, 사운드 설정 저장/불러오기
- `scripts/title.gd`, `scenes/title.tscn`
  - 타이틀, 시작, 레벨 선택, 조작법, 설정, 사운드, 종료(데스크톱 전용)
  - 레벨 잠금/별점/최고 기록 표시
  - 마스터/음악/효과음 볼륨, 전체화면
- `scripts/main.gd`
  - 레벨 상태, 타이머, 코인, 골 지점, 체크포인트, 열쇠/문, 승패, 다음 레벨
  - `level_id`, `level_display_name`, `next_level_path`, `is_final_level`, `requires_key`, `time_limit` export
- `scripts/hud.gd`
  - 코인/시간/최고 기록/목표, 한국어 안내, 깃발 방향 화살표, 결과 화면, 일시정지, 사운드
- `scripts/music.gd`
  - 배경 음악 루프 재생
- `objects/key.gd`, `objects/key.tscn`
  - 열쇠 획득, 문 열기 신호
- `objects/door.gd`, `objects/door.tscn`
  - 잠긴 문, 열쇠 획득 시 위로 열림
- `scripts/player.gd`
  - 이동/더블 점프, 코인, 체크포인트 리스폰, 위험 오브젝트 리스폰
- `scripts/view.gd`
  - 카메라 회전/줌, 벽 충돌 시 카메라 거리 보정
- `objects/checkpoint.gd`, `objects/checkpoint.tscn`
  - 체크포인트 감지, 리스폰 위치, 체크 표시
- `objects/moving_platform.gd`, `objects/moving_platform.tscn`
  - 좌우/앞뒤로 움직이는 발판
- `objects/hazard.gd`, `objects/hazard.tscn`
  - 닿으면 체크포인트로 리스폰시키는 위험 오브젝트
- `objects/brick.gd`
  - 아래에서 부수면 숨김, 리스폰 시 복구
- `objects/platform_falling.gd`
  - 밟으면 낙하, 리스폰 시 복구

## 레벨 추가 방법

1. 기존 `scenes/level_2.tscn`을 복사해 새 레벨 씬을 만듭니다.
2. 루트 `Main`에서 아래 export를 설정합니다.
   - `level_id`: 저장 키 (예: `level_3`)
   - `level_display_name`: 표시 이름
   - `next_level_path`: 다음 레벨 경로 (`""`이면 마지막)
   - `is_final_level`: 마지막 레벨이면 `true`
   - `requires_key`: 열쇠/문 레벨이면 `true`
   - `time_limit`: 제한 시간
   - `coins_total`: 필요한 코인 수
   - `goal_position`, `goal_size`: 골 지점 위치/크기
3. `scripts/game_state.gd`의 `LEVELS` 배열에 레벨을 추가합니다.
4. 체크포인트/코인/발판을 배치하고, 메인 씬에서 실행해 확인합니다.

## 게임 필/편의 기능

- 코요테 타임 0.12초, 점프 버퍼 0.12초
- 코인 획득 시 HUD 숫자 팝 애니메이션
- 남은 시간 30초 경고
- 1레벨 첫 시작 시 더블 점프/체크포인트 안내
- 타이틀 `조작법` 패널
- HUD 목표 표시와 깃발 방향 화살표
- 배경 음악 루프, 사운드 켜기/끄기
- 마스터/음악/효과음 볼륨과 전체화면 설정(저장됨)
- 오디오 버스 `Master`/`Music`/`SFX` 분리

## 웹 빌드

Godot 4.8 Web export로 웹 게임을 빌드합니다.

- 빌드 스크립트: `./scripts/build_web.sh`
- 빌드: `build/web/`
- itch.io 업로드용 ZIP: `build/coin-rush-web.zip`
- 배포: <https://wbmaker2.github.io/coin-rush/>
- 자세한 내용: `docs/WEB_BUILD.md`

## 기준 버전

- Godot 4.8 stable
- Godot AI 4.5.3
- 테스트: 2026-12-13

## 크레딧

- Kenney Starter Kit 3D Platformer 에셋 (MIT / CC0)
- Noto Sans KR 폰트 (SIL Open Font License 1.1, `fonts/OFL.txt`)
- Godot AI
