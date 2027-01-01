# Local Quota Files (Antigravity & Muse)

NotchBar can optionally display usage quotas for tools that do not expose a native hook API (such as **Antigravity** and **Muse**) by watching local JSON files.

- **Private by default:** NotchBar only reads local files on your Mac and makes **zero** network requests.
- **Zero idle overhead:** Uses a kernel file-system watcher (`DispatchSourceFileSystemObject`) only when the directory exists, plus a refresh when you open the notch.
- **Fail safe:** Missing, partial, or invalid files are silently ignored, leaving the UI unchanged.

## Directory

```text
~/Library/Application Support/NotchBar/quotas/
```

You can open (and create) this folder from **Settings > Local Quotas > Open Folder**.

## 1. Antigravity (`antigravity.json`)

Place `antigravity.json` in the quotas directory. Both structured and flat `quota` schemas are supported.

### Structured schema

```json
{
  "gemini": {
    "five_hour": { "used_percent": 28, "reset_at": "2026-12-26T04:06:27Z" },
    "week": { "remaining_percent": 82, "reset_at": "2026-12-28T05:11:40Z" }
  },
  "claude": {
    "five_hour": { "used_percent": 12 },
    "week": { "used_percent": 5, "reset_text": "12/29 09:00" }
  }
}
```

### Flat `quota` schema

```json
{
  "updated": 1798241030,
  "quota": {
    "gemini-5h": { "remaining_fraction": 0.72, "reset_epoch": 1798257987 },
    "gemini-weekly": { "remaining_fraction": 0.82, "reset_epoch": 1798434700 },
    "3p-5h": { "remaining_fraction": 1.0 },
    "3p-weekly": { "remaining_fraction": 1.0 }
  }
}
```

## 2. Muse (`muse.json`)

```json
{
  "used_percent": 36,
  "remaining_percent": 64,
  "plan": "Weekly",
  "reset_text": "12/27 17:40"
}
```

## Field Rules

- Every window is normalized to **used %** (`0...100`), matching NotchBar's color scale (white by default, amber at `>= 85%`, red at `>= 95%`).
- Provide any one of `used_percent`, `remaining_percent`, or `remaining_fraction` (`0.0...1.0`).
- Optional reset fields: `reset_epoch` (Unix seconds or ms), `reset_at` / `reset_time` (ISO-8601), `reset_time` (Unix seconds or ms), `reset_in_seconds` (relative to `updated`, Unix seconds), or plain `reset_text`.
- 5-hour windows render as a live countdown; weekly windows render as a local reset timestamp.
