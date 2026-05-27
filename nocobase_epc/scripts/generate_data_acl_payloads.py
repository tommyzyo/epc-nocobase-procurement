#!/usr/bin/env python3
import json
import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "acl_payloads"
OUT_DIR.mkdir(exist_ok=True)

DB = {
    "host": os.environ.get("NOCOBASE_DB_HOST", "127.0.0.1"),
    "user": os.environ.get("NOCOBASE_DB_USER", "nocobase"),
    "name": os.environ.get("NOCOBASE_DB_NAME", "epc_nocobase"),
    "password": os.environ.get("NOCOBASE_DB_PASSWORD"),
    "psql": os.environ.get("PSQL", "psql"),
}

COLLECTIONS = [
    "epcProjects",
    "epcBomItems",
    "epcSupplyPackages",
    "epcPackageItems",
    "epcClarifications",
    "epcTasks",
    "epcTodoItems",
    "epcSuppliers",
    "epcInquiries",
    "epcQuotes",
    "epcDeliveryBatches",
    "epcDocuments",
    "epcProjectDashboard",
    "epcPackageProgress",
    "epcUserWorkload",
    "epcTaskCompletion",
]

COMMERCIAL_ACTIONS = {
    "epcProjects": ["view", "update"],
    "epcBomItems": ["view"],
    "epcSupplyPackages": ["view", "update"],
    "epcPackageItems": ["view"],
    "epcClarifications": ["view", "create", "update"],
    "epcTasks": ["view", "update"],
    "epcTodoItems": ["view", "update"],
    "epcSuppliers": ["view"],
    "epcInquiries": ["view", "update"],
    "epcQuotes": ["view", "create", "update"],
    "epcDeliveryBatches": ["view"],
    "epcDocuments": ["view", "create", "update"],
    "epcProjectDashboard": ["view"],
    "epcPackageProgress": ["view"],
    "epcUserWorkload": ["view"],
    "epcTaskCompletion": ["view"],
}

EXPEDITOR_ACTIONS = {
    "epcProjects": ["view"],
    "epcBomItems": ["view", "update"],
    "epcSupplyPackages": ["view", "update"],
    "epcPackageItems": ["view", "create", "update"],
    "epcClarifications": ["view", "update"],
    "epcTasks": ["view", "update"],
    "epcTodoItems": ["view", "update"],
    "epcSuppliers": ["view", "create", "update"],
    "epcInquiries": ["view", "create", "update"],
    "epcQuotes": ["view", "create", "update"],
    "epcDeliveryBatches": ["view", "update"],
    "epcDocuments": ["view", "create", "update"],
    "epcProjectDashboard": ["view"],
    "epcPackageProgress": ["view"],
    "epcUserWorkload": ["view"],
    "epcTaskCompletion": ["view"],
}

FIELD_CONFIG_ACTIONS = {"create", "view", "update", "export", "importXlsx"}


def psql_json(sql: str):
    if not DB["password"]:
        raise SystemExit("Set NOCOBASE_DB_PASSWORD or source .env before generating ACL payloads.")
    env = {"PGPASSWORD": DB["password"]}
    result = subprocess.run(
        [
            DB["psql"],
            "-h",
            DB["host"],
            "-U",
            DB["user"],
            "-d",
            DB["name"],
            "-At",
            "-c",
            sql,
        ],
        env=env,
        check=True,
        text=True,
        capture_output=True,
    )
    return json.loads(result.stdout)


def load_fields():
    names = ",".join("'" + item + "'" for item in COLLECTIONS)
    rows = psql_json(
        f"""
        select json_object_agg("collectionName", fields)
        from (
          select
            "collectionName",
            json_agg(name order by sort nulls last, name) as fields
          from fields
          where "collectionName" in ({names})
          group by "collectionName"
        ) s;
        """
    )
    missing = sorted(set(COLLECTIONS) - set(rows.keys()))
    if missing:
      raise SystemExit(f"Missing collection fields: {', '.join(missing)}")
    return rows


def build_payload(role_actions, fields_by_collection):
    resources = []
    for collection_name in COLLECTIONS:
        actions = []
        for action_name in role_actions[collection_name]:
            action = {"name": action_name, "scopeKey": "all"}
            if action_name in FIELD_CONFIG_ACTIONS:
                action["fields"] = fields_by_collection[collection_name]
            actions.append(action)
        resources.append(
            {
                "name": collection_name,
                "usingActionsConfig": True,
                "actions": actions,
            }
        )
    return {"dataSourceKey": "main", "resources": resources}


def main():
    fields = load_fields()
    files = {
        "commercial_data_permissions.draft.json": COMMERCIAL_ACTIONS,
        "expeditor_data_permissions.draft.json": EXPEDITOR_ACTIONS,
    }
    for filename, actions in files.items():
        payload = build_payload(actions, fields)
        (OUT_DIR / filename).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )


if __name__ == "__main__":
    main()
