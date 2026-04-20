---
name: eagle-save-image-to-library
description: Save images into Eagle through MCP with deterministic URL ingestion, Pinterest pin normalization, tagging, folder placement, and result verification. Use when users ask to collect web images, screenshots, or reference pictures directly into Eagle, especially prompts like "保存到 Eagle", "导入图片到 Eagle", "批量抓图入库", or when raw Pinterest links fail with file-format errors.
---

# Eagle Image Save To Library

Execute deterministic image-ingest flow into Eagle via MCP.

## Core Flow

1. Confirm input type and scope.
2. Verify Eagle MCP endpoint health (`http://127.0.0.1:41596/health`).
3. Normalize Pinterest page URLs into direct `i.pinimg.com` image URLs.
4. Save image(s) with MCP `tools/call` -> `item_add`.
5. Apply tags/folder metadata.
6. Verify success/failure and report item IDs.

## Input Contract

Collect these fields before writing:

- `source`: single URL, URL list, or local file path list.
- `target_folder`: destination folder in Eagle (optional).
- `tags`: tag list (optional but recommended).

If folder/tags are missing, proceed with default import and report gaps.

## Preferred Path (MCP)

Use Eagle MCP HTTP endpoint (`http://127.0.0.1:41596/mcp`) with:

- method: `tools/call`
- tool name: `item_add`
- source type: `url` for network images, `path` for local files

Pinterest handling:

- Do not send `https://www.pinterest.com/pin/...` directly to Eagle.
- First resolve page URL to direct image URL (`https://i.pinimg.com/...`), then import.
- This prevents `File format is not recognized` caused by HTML page responses.

Batch rule:

- Use chunk size 5-20 URLs.
- Continue on partial failures and return failed entries.

If any batch partially fails, report failed URLs and continue with the rest.

## Scripted Path

Use bundled script for deterministic execution:

```bash
scripts/import-to-eagle-mcp.sh "<url>" [name] [tags_csv]
```

Examples:

```bash
scripts/import-to-eagle-mcp.sh "https://www.pinterest.com/pin/11047961582664132/" "pin-11047961582664132" "pinterest,mcp-import"
scripts/import-to-eagle-mcp.sh "https://example.com/image.jpg" "hero-ref" "reference,design"
```

## Fallback Path (Eagle HTTP API)

Use only when MCP is unavailable or tool call fails consistently.

- API endpoint: `POST /api/item/addFromURL`
- Batch endpoint: `POST /api/item/addFromURLs`
- Keep the same metadata mapping (folder, tags, name) where fields are supported.

Do not invent unsupported fields. Return exact failed inputs.

## Safety Rules

- Default to non-destructive actions.
- Do not delete or overwrite existing assets unless user explicitly requests it.
- For large imports (>100 URLs), preview count and run a pilot batch first.

## Output Format

Return:

- `goal`: one-line task intent.
- `scope`: source count + target folder.
- `actions`: tool/API path and operations executed.
- `result`: success count, failure count, created item IDs.
- `failed_items`: URLs or files that failed (if any).
- `next_step`: one concrete recommendation.

## References

- Read `references/eagle-mcp-server-cn.md` for capability notes and official links.
