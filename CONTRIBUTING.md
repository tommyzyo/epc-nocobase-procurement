# Contributing

This project is expected to be developed by humans and AI coding agents together. Keep changes small, explicit, and easy to review.

## Before You Start

Read these files first:

1. `nocobase_epc/DEVELOPMENT_REQUIREMENTS.md`
2. `nocobase_epc/AGENT_HANDOFF.md`
3. `nocobase_epc/EPC_Procurement_SOP.md`

## Development Rules

- Keep NocoBase page blueprints in `nocobase_epc/workbench_blueprints/`.
- Keep SQL and migration-like scripts in `nocobase_epc/scripts/`.
- Keep view collection metadata in `nocobase_epc/view_collection_payloads/`.
- Do not commit real customer documents, local database dumps, secrets, or runtime folders.
- If a page blueprint changes, verify the live page in a browser.
- If SQL changes, make the script idempotent where practical and document data effects.
- If permissions change, verify with all three business roles: technical support, commercial, and expeditor.

## Validation

Run at minimum:

```bash
bash nocobase_epc/scripts/verify_epc_state.sh
```

For UI changes, also open the affected NocoBase page and confirm there is no `渲染失败` error.

## Pull Requests

Every pull request should include:

- Scope of change.
- Data model impact.
- Page blueprint impact.
- Permission impact.
- Scripts or migrations that must be run.
- Validation evidence.
