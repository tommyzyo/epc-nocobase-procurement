#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${NOCOBASE_URL:-http://127.0.0.1:13000}"
DB_HOST="${NOCOBASE_DB_HOST:-127.0.0.1}"
DB_NAME="${NOCOBASE_DB_NAME:-epc_nocobase}"
DB_USER="${NOCOBASE_DB_USER:-nocobase}"
DB_PASSWORD="${NOCOBASE_DB_PASSWORD:?Set NOCOBASE_DB_PASSWORD or source .env before running this script}"
PSQL="${PSQL:-psql}"

echo "== NocoBase health =="
curl -fsS "$BASE_URL/api/__health_check"
echo

run_sql() {
  PGPASSWORD="$DB_PASSWORD" "$PSQL" -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 "$@"
}

echo "== EPC collection manager entries =="
run_sql -Atc "select count(*) from collections where name like 'epc%';"

echo "== EPC database tables =="
run_sql -Atc "select count(*) from information_schema.tables where table_schema='public' and table_name like 'epc%';"

echo "== EPC workbench pages =="
run_sql -P pager=off -c "select id, title, type from \"desktopRoutes\" where \"parentId\" = (select id from \"desktopRoutes\" where title='EPC 采购协作' and type='group' limit 1) order by sort;"

echo "== Users and roles =="
run_sql -P pager=off -c "select id, username, nickname, email from users where username in ('admin','tech_support','commercial','expeditor') order by id;"
run_sql -P pager=off -c "select \"roleName\", \"userId\" from \"rolesUsers\" where \"userId\" in (select id from users where username in ('tech_support','commercial','expeditor')) order by \"userId\", \"roleName\";"

echo "== EPC desktop route permissions by role =="
run_sql -P pager=off -c "select \"roleName\", count(*) as route_count from \"rolesDesktopRoutes\" where \"roleName\" in ('technical_support','commercial','expeditor') group by \"roleName\" order by \"roleName\";"
run_sql -P pager=off -c "select rdr.\"roleName\", dr.title, dr.type from \"rolesDesktopRoutes\" rdr join \"desktopRoutes\" dr on dr.id=rdr.\"desktopRouteId\" where rdr.\"roleName\" in ('technical_support','commercial','expeditor') and (dr.\"parentId\" = 366624626835456 or dr.id=366624626835456) order by rdr.\"roleName\", dr.sort;"

echo "== SOP task and todo counts =="
run_sql -P pager=off -c "select 'epcTasks' as table_name, count(*) from \"epcTasks\" union all select 'epcTodoItems', count(*) from \"epcTodoItems\";"

echo "== Todo external follow-up fields =="
run_sql -P pager=off -c "select name, type, interface from fields where \"collectionName\"='epcTodoItems' and name in ('externalSourceType','externalOrganization','externalContact','externalPhone','externalSummary','externalQuotedAmount','externalDeliveryNote','nextFollowUpAt') order by sort nulls last, name;"

echo "== Procurement sample counts =="
run_sql -P pager=off -c "select 'epcSupplyPackages' as table_name, count(*) from \"epcSupplyPackages\" union all select 'epcSuppliers', count(*) from \"epcSuppliers\" union all select 'epcInquiries', count(*) from \"epcInquiries\" union all select 'epcClarifications', count(*) from \"epcClarifications\";"

echo "== Opportunity BOM import counts =="
run_sql -P pager=off -c "select 'opportunity_packages' as metric, count(*) from \"epcSupplyPackages\" where \"packageCode\" like 'OPP-PKG-%' union all select 'opportunity_bom_items', count(*) from \"epcBomItems\" where \"sourceRowId\" like 'OPP-%' union all select 'opportunity_package_links', count(*) from \"epcPackageItems\" pi join \"epcBomItems\" b on b.id = pi.\"bomItemId\" where b.\"sourceRowId\" like 'OPP-%';"

echo "== Package follow-up distribution =="
run_sql -P pager=off -c "select u.username, count(todo.id) as package_todos from users u left join \"epcTodoItems\" todo on todo.\"assigneeId\"=u.id and todo.\"taskId\" in (select id from \"epcTasks\" where \"packageId\" in (select id from \"epcSupplyPackages\" where \"packageCode\" like 'OPP-PKG-%')) where u.username in ('tech_support','commercial','expeditor') group by u.username order by u.username;"

echo "== Inquiry plan counts =="
run_sql -P pager=off -c "select status, count(*) from \"epcInquiries\" group by status order by status;"

echo "== Progress views =="
run_sql -P pager=off -c "select table_name from information_schema.views where table_schema='public' and table_name in ('epc_v_package_progress','epc_v_user_workload','epc_v_project_dashboard','epc_v_task_completion') order by table_name;"

echo "== Progress view collections =="
run_sql -P pager=off -c "select name, title, options->>'template' as template, options->>'viewName' as view_name, options->>'filterTargetKey' as filter_target_key from collections where name in ('epcPackageProgress','epcUserWorkload','epcProjectDashboard','epcTaskCompletion') order by name;"

echo "== Task completion board sample =="
run_sql -P pager=off -c "select project_code, progress_stage, task_count, pending_task_count, completed_task_count, task_completion_rate, todo_count, pending_todo_count, todo_submission_rate from epc_v_task_completion;"

echo "== EPC native workflows =="
run_sql -P pager=off -c "select w.id, w.title, w.type, w.enabled, w.executed, count(n.id) as node_count from workflows w left join flow_nodes n on n.\"workflowId\" = w.id where w.title like 'EPC %' group by w.id, w.title, w.type, w.enabled, w.executed order by w.id;"
