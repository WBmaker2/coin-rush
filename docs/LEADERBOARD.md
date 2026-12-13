# 리더보드

Coin Rush의 리더보드는 **로컬 기록**과 **선택적 온라인 서버** 두 가지로 동작합니다.

## 로컬 리더보드

- 레벨을 클리어하면 `GameState.add_leaderboard_entry()`가 기록을 추가합니다.
- 레벨별 상위 5개를 저장하고, 타이틀 `레벨 선택 → 리더보드`에서 상위 2개를 표시합니다.
- 기록 항목: 시간, 별점, 날짜
- 저장 위치: `user://coin_rush_save.cfg`의 `[leaderboard]` 섹션
- 서버가 없어도 항상 동작합니다.

## 온라인 리더보드

### 현재 구현된 것

- `Leaderboard` 오토로드
  - `submit(level_id, seconds, stars)` — 서버 URL이 설정된 경우 `POST /scores`
  - `fetch(level_id, callback)` — `GET /scores?level_id=...`
- 서버 URL은 `project.godot`의 `[leaderboard] url`에서 읽습니다.

```ini
[leaderboard]

url="https://your-worker.example.workers.dev"
```

URL이 비어 있으면 온라인 전송/조회를 하지 않고 로컬 모드로 동작합니다.

### 서버 API 계약

**POST `/scores`**

```json
{
  "level_id": "level_1",
  "time": 72.31,
  "stars": 3,
  "name": "YOU"
}
```

- 레벨별 상위 기록을 저장합니다.
- 응답: `201 Created` 또는 `200 OK`

**GET `/scores?level_id=level_1`**

```json
[
  { "name": "YOU", "time": 72.31, "stars": 3, "date": "2026-12-13" },
  { "name": "AAA", "time": 75.2, "stars": 3, "date": "2026-12-13" }
]
```

### Cloudflare Worker 예시

```js
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const cors = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Headers": "Content-Type",
      "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
      "Content-Type": "application/json"
    };
    if (request.method === "OPTIONS") return new Response(null, { headers: cors });

    if (request.method === "POST" && url.pathname === "/scores") {
      const body = await request.json();
      const level = String(body.level_id || "");
      const time = Number(body.time);
      if (!/^level_[1-5]$/.test(level) || !isFinite(time) || time <= 0) {
        return new Response(JSON.stringify({ error: "invalid score" }), { status: 400, headers: cors });
      }
      const key = `scores:${level}`;
      const existing = JSON.parse(await env.SCORES.get(key) || "[]");
      existing.push({
        name: String(body.name || "YOU").slice(0, 8),
        time,
        stars: Math.max(1, Math.min(3, Number(body.stars) || 1)),
        date: new Date().toISOString().slice(0, 10)
      });
      existing.sort((a, b) => a.time - b.time);
      await env.SCORES.put(key, JSON.stringify(existing.slice(0, 50)));
      return new Response(JSON.stringify({ ok: true }), { status: 201, headers: cors });
    }

    if (request.method === "GET" && url.pathname === "/scores") {
      const level = url.searchParams.get("level_id") || "";
      if (!/^level_[1-5]$/.test(level)) {
        return new Response(JSON.stringify({ error: "level_id required" }), { status: 400, headers: cors });
      }
      const data = await env.SCORES.get(`scores:${level}`) || "[]";
      return new Response(data, { headers: cors });
    }

    return new Response(JSON.stringify({ error: "not found" }), { status: 404, headers: cors });
  }
};
```

`wrangler.toml`:

```toml
name = "coin-rush-leaderboard"
main = "src/index.js"
compatibility_date = "2026-12-13"

[[kv_namespaces]]
binding = "SCORES"
id = "KV_NAMESPACE_ID"
```

배포:

```bash
npx wrangler kv namespace create SCORES
# 출력된 id를 wrangler.toml에 넣기
npx wrangler deploy
```

### 주의사항

- 클라이언트가 보낸 시간은 위조될 수 있습니다. 공개 경쟁용으로 쓰려면 서버 측 검증(레벨 클리어 이벤트, 서명, 계정)이 필요합니다.
- 닉네임은 8자로 제한하고 개인정보를 받지 않는 것을 권장합니다.
- 서버 URL을 설정하지 않으면 로컬 리더보드만 사용합니다.
- 이번 구현은 **클라이언트 + 로컬 폴백 + 서버 템플릿**까지이며, 실제 공개 서버는 위 Worker를 배포한 뒤 URL을 넣어야 동작합니다.
