# EPC Procurement Collaboration for NocoBase

This repository contains a NocoBase-based EPC domestic procurement collaboration system. It focuses on BOM import, supply-package breakdown, inquiry follow-up, supplier quotation tracking, internal task boards, and EPC delivery progress dashboards.

The project is currently designed for a China-based trade subcontractor serving EPC general contractors. The first-stage business scope is domestic product delivery, not overseas labor, installation, or commissioning.

## What Is Included

- NocoBase workbench page blueprints.
- EPC procurement SOP and development requirements.
- SQL scripts for progress views and status synchronization.
- Seed scripts for roles, tasks, opportunity BOM data, suppliers, inquiries, and dashboards.
- Draft ACL payloads for commercial and expeditor roles.
- Agent handoff documentation for future AI-assisted development.

## What Is Not Included

- NocoBase upstream source code.
- Real customer BOM files, drawings, quotation files, or contracts.
- Local database dumps.
- Production secrets, Feishu webhooks, VPS credentials, or private keys.

## Key Documents

- [Development requirements](./nocobase_epc/DEVELOPMENT_REQUIREMENTS.md)
- [Agent handoff](./nocobase_epc/AGENT_HANDOFF.md)
- [Procurement SOP](./nocobase_epc/EPC_Procurement_SOP.md)
- [Role permission matrix](./nocobase_epc/EPC_Role_Permission_Matrix.md)
- [Open-source release checklist](./nocobase_epc/OPEN_SOURCE_RELEASE_CHECKLIST.md)
- [Local NocoBase notes](./nocobase_epc/README.md)

## Local Setup

Copy the environment example and fill local values:

```bash
cp .env.example .env
set -a
source .env
set +a
```

Start the local NocoBase app after installing and initializing NocoBase:

```bash
nb app start -e epcdeliveryapp --yes --port 13000
```

Run the environment check:

```bash
bash nocobase_epc/scripts/verify_epc_state.sh
```

## Repository Policy

Do not commit real customer files, production credentials, database backups, or generated runtime folders. See [.gitignore](./.gitignore) and [OPEN_SOURCE_RELEASE_CHECKLIST.md](./nocobase_epc/OPEN_SOURCE_RELEASE_CHECKLIST.md).

## License

MIT License. See [LICENSE](./LICENSE).
