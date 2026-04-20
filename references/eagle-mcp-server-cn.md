# Eagle MCP / API Notes

Official article:
- https://cn.eagle.cool/support/article/eagle-mcp-server

Related official API docs:
- https://api.eagle.cool/item/add-from-url
- https://api.eagle.cool/item/add-from-urls

## Confirmed Capability

- Eagle API supports importing image or media from URL (`addFromURL`, `addFromURLs`).
- Eagle MCP plugin exposes `tools/call` with `item_add` (source type `url`/`path`) for ingestion.

## Execution Guidance

1. Prefer MCP tool path for agent-native workflow.
2. If MCP tool is unavailable, fallback to Eagle HTTP API endpoints.
3. Always verify count changes after write calls.
4. For Pinterest links, resolve `pinterest.com/pin/...` to direct `i.pinimg.com/...` before import.

## Known Error Pattern

- Error: `File format is not recognized`
  - Typical cause: importing page URL (HTML) instead of image URL.
  - Fix: resolve direct image URL first, then call MCP `item_add`.

## Compatibility Notes

- Eagle has publicly announced MCP support direction in Eagle 5 roadmap updates.
- Treat version-specific behavior as environment-dependent and re-check official page before strict assumptions.
