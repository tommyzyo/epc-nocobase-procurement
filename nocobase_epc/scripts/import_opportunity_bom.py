#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import subprocess
import tempfile
from decimal import Decimal, InvalidOperation
from pathlib import Path

from openpyxl import load_workbook


DEFAULT_DB = {
    "host": "127.0.0.1",
    "name": "epc_nocobase",
    "user": "nocobase",
    "psql": "psql",
}


def sql_quote(value):
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float, Decimal)):
        return str(value)
    text = str(value)
    return "'" + text.replace("'", "''") + "'"


def to_text(value):
    if value is None:
        return None
    text = str(value).strip()
    return text or None


def to_decimal(value):
    if value is None:
        return None
    try:
        return Decimal(str(value))
    except (InvalidOperation, ValueError):
        return None


def availability(priority):
    return {"A": "可供", "B": "待判断", "C": "需澄清"}.get(to_text(priority), "待判断")


def package_priority(a_count, b_count, c_count):
    if a_count:
        return "高"
    if b_count:
        return "普通"
    if c_count:
        return "低"
    return "普通"


def package_status(a_count, b_count):
    return "待询价" if a_count or b_count else "待拆包确认"


def read_sheet(path: Path, sheet_name: str):
    wb = load_workbook(path, read_only=True, data_only=True)
    ws = wb[sheet_name]
    rows = ws.iter_rows(values_only=True)
    headers = [to_text(cell) for cell in next(rows)]
    for excel_row, row in enumerate(rows, start=2):
        if not any(cell is not None and str(cell).strip() for cell in row):
            continue
        yield excel_row, {headers[i]: row[i] if i < len(row) else None for i in range(len(headers))}


def build_sql(args):
    source = Path(args.source).resolve()
    package_rows = list(read_sheet(source, "供货包汇总"))
    detail_rows = list(read_sheet(source, "机会明细"))

    package_code_by_name = {}
    statements = [
        "begin;",
        "set local statement_timeout = '60s';",
        "select setval('\"epcSupplyPackages_id_seq\"', greatest((select coalesce(max(id),1) from \"epcSupplyPackages\"), 1), true);",
        "select setval('\"epcBomItems_id_seq\"', greatest((select coalesce(max(id),1) from \"epcBomItems\"), 1), true);",
        "select setval('\"epcPackageItems_id_seq\"', greatest((select coalesce(max(id),1) from \"epcPackageItems\"), 1), true);",
    ]

    for index, (_, row) in enumerate(package_rows, start=1):
        name = to_text(row.get("供货包"))
        if not name:
            continue
        code = f"OPP-PKG-{index:03d}"
        package_code_by_name[name] = code
        a_count = int(row.get("A项") or 0)
        b_count = int(row.get("B项") or 0)
        c_count = int(row.get("C项") or 0)
        summary_parts = [
            f"典型产品：{to_text(row.get('典型产品')) or ''}",
            f"推进建议：{to_text(row.get('推进建议')) or ''}",
            f"主要风险：{to_text(row.get('主要风险')) or ''}",
        ]
        values = {
            "project_code": args.project_code,
            "packageCode": code,
            "packageName": name,
            "discipline": to_text(row.get("涉及专业")),
            "priority": package_priority(a_count, b_count, c_count),
            "status": package_status(a_count, b_count),
            "bomItemCount": int(row.get("BOM行数") or 0),
            "scopeSummary": "\n".join(summary_parts),
        }
        statements.append(
            """
insert into "epcSupplyPackages"
("createdAt", "updatedAt", "projectId", "packageCode", "packageName", discipline, priority, status, "bomItemCount", "scopeSummary", "createdById", "updatedById")
select now(), now(), p.id, {packageCode}, {packageName}, {discipline}, {priority}, {status}, {bomItemCount}, {scopeSummary}, {user_id}, {user_id}
from "epcProjects" p
where p.code = {project_code}
on conflict ("packageCode") do update
set "updatedAt" = now(),
    "packageName" = excluded."packageName",
    discipline = excluded.discipline,
    priority = excluded.priority,
    status = excluded.status,
    "scopeSummary" = excluded."scopeSummary",
    "updatedById" = excluded."updatedById";
            """.format(
                **{k: sql_quote(v) for k, v in values.items()},
                user_id=args.user_id,
            )
        )

    for excel_row, row in detail_rows:
        package_name = to_text(row.get("供货包"))
        package_code = package_code_by_name.get(package_name)
        if not package_code:
            continue
        source_row_id = f"OPP-{excel_row}"
        quantity = to_decimal(row.get("工程量估算"))
        raw_data = {
            "sourceFile": str(source.name),
            "sourceSheet": "机会明细",
            "excelRow": excel_row,
            "supplyPackage": package_name,
            "productOpportunityCategory": to_text(row.get("产品机会分类")),
            "priority": to_text(row.get("优先级")),
            "supplyDifficulty": to_text(row.get("供货难度")),
            "suggestedAction": to_text(row.get("建议动作")),
            "riskOrClarification": to_text(row.get("关键风险/需确认")),
            "quoteStatus": to_text(row.get("报价状态")),
            "originalQuantity": to_text(row.get("工程量原值")),
        }
        notes = "；".join(
            part
            for part in [
                f"供货包：{package_name}" if package_name else "",
                f"分类：{raw_data['productOpportunityCategory']}" if raw_data["productOpportunityCategory"] else "",
                f"建议：{raw_data['suggestedAction']}" if raw_data["suggestedAction"] else "",
                f"风险/需确认：{raw_data['riskOrClarification']}" if raw_data["riskOrClarification"] else "",
                f"备注：{to_text(row.get('备注'))}" if to_text(row.get("备注")) else "",
            ]
            if part
        )
        values = {
            "project_code": args.project_code,
            "sourceRowId": source_row_id,
            "itemCode": to_text(row.get("原序号")),
            "itemName": to_text(row.get("项目名称")),
            "specification": to_text(row.get("规格型号或技术参数")),
            "quantity": quantity,
            "unit": to_text(row.get("单位")),
            "discipline": to_text(row.get("专业")),
            "systemName": to_text(row.get("系统/分部")),
            "supplyAvailability": availability(row.get("优先级")),
            "status": "已拆包",
            "rawData": json.dumps(raw_data, ensure_ascii=False),
            "notes": notes,
            "packageCode": package_code,
        }
        statements.append(
            """
insert into "epcBomItems"
("createdAt", "updatedAt", "projectId", "sourceRowId", "itemCode", "itemName", specification, quantity, unit, discipline, "systemName", "supplyAvailability", status, "rawData", notes, "createdById", "updatedById")
select now(), now(), p.id, {sourceRowId}, {itemCode}, {itemName}, {specification}, {quantity}, {unit}, {discipline}, {systemName}, {supplyAvailability}, {status}, {rawData}::jsonb, {notes}, {user_id}, {user_id}
from "epcProjects" p
where p.code = {project_code}
  and not exists (select 1 from "epcBomItems" b where b."sourceRowId" = {sourceRowId});

insert into "epcPackageItems"
("createdAt", "updatedAt", "packageId", "bomItemId", quantity, notes, "createdById", "updatedById")
select now(), now(), sp.id, b.id, b.quantity, {notes}, {user_id}, {user_id}
from "epcSupplyPackages" sp
join "epcBomItems" b on b."sourceRowId" = {sourceRowId}
where sp."packageCode" = {packageCode}
  and not exists (
    select 1 from "epcPackageItems" pi
    where pi."packageId" = sp.id and pi."bomItemId" = b.id
  );
            """.format(
                **{k: sql_quote(v) for k, v in values.items()},
                user_id=args.user_id,
            )
        )

    statements.append(
        """
update "epcSupplyPackages" sp
set "updatedAt" = now(),
    "bomItemCount" = linked.item_count
from (
  select "packageId", count(*)::int as item_count
  from "epcPackageItems"
  group by "packageId"
) linked
where linked."packageId" = sp.id
  and sp."packageCode" like 'OPP-PKG-%';
"""
    )
    statements.append(
        """
select 'imported_opportunity_packages' as metric, count(*) from "epcSupplyPackages" where "packageCode" like 'OPP-PKG-%'
union all
select 'imported_opportunity_bom_items', count(*) from "epcBomItems" where "sourceRowId" like 'OPP-%'
union all
select 'imported_opportunity_package_links', count(*) from "epcPackageItems" pi join "epcBomItems" b on b.id = pi."bomItemId" where b."sourceRowId" like 'OPP-%';
"""
    )
    statements.append("commit;")
    return "\n".join(statements)


def run_psql(sql_text, args):
    with tempfile.NamedTemporaryFile("w", suffix=".sql", delete=False, encoding="utf-8") as sql_file:
        sql_file.write(sql_text)
        sql_path = sql_file.name
    env = os.environ.copy()
    env["PGPASSWORD"] = args.db_password
    cmd = [
        args.psql,
        "-h",
        args.db_host,
        "-U",
        args.db_user,
        "-d",
        args.db_name,
        "-v",
        "ON_ERROR_STOP=1",
        "-f",
        sql_path,
    ]
    try:
        subprocess.run(cmd, check=True, env=env)
    finally:
        Path(sql_path).unlink(missing_ok=True)


def parse_args():
    parser = argparse.ArgumentParser(description="Import EPC opportunity BOM workbook into NocoBase PostgreSQL tables.")
    parser.add_argument("--source", default="outputs/可供产品机会表.xlsx")
    parser.add_argument("--project-code", default="UNERVEN-DEV-001")
    parser.add_argument("--user-id", type=int, default=2)
    parser.add_argument("--db-host", default=os.environ.get("NOCOBASE_DB_HOST", DEFAULT_DB["host"]))
    parser.add_argument("--db-name", default=os.environ.get("NOCOBASE_DB_NAME", DEFAULT_DB["name"]))
    parser.add_argument("--db-user", default=os.environ.get("NOCOBASE_DB_USER", DEFAULT_DB["user"]))
    parser.add_argument("--db-password", default=os.environ.get("NOCOBASE_DB_PASSWORD"))
    parser.add_argument("--psql", default=os.environ.get("PSQL", DEFAULT_DB["psql"]))
    parser.add_argument("--dry-run-sql", action="store_true")
    return parser.parse_args()


def main():
    args = parse_args()
    if not args.db_password:
        raise SystemExit("Set NOCOBASE_DB_PASSWORD or pass --db-password before importing data.")
    sql_text = build_sql(args)
    if args.dry_run_sql:
        print(sql_text)
        return
    run_psql(sql_text, args)


if __name__ == "__main__":
    main()
