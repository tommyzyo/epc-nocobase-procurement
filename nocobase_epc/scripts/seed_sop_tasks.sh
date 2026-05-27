#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${NOCOBASE_URL:-http://127.0.0.1:13000}"
ACCOUNT="${NOCOBASE_ACCOUNT:-admin}"
PASSWORD="${NOCOBASE_PASSWORD:?Set NOCOBASE_PASSWORD or source .env before running this script}"
TMP_DIR="${TMPDIR:-/tmp}/epc_nocobase_seed"

mkdir -p "$TMP_DIR"

curl -s -X POST "$BASE_URL/api/auth:signIn" \
  -o "$TMP_DIR/login.json" \
  -H 'Content-Type: application/json' \
  -H 'X-Authenticator: basic' \
  --data "$(node -e 'console.log(JSON.stringify({ account: process.argv[1], password: process.argv[2] }))' "$ACCOUNT" "$PASSWORD")"

TOKEN="$(node -e 'const fs=require("fs"); process.stdout.write(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data.token)' "$TMP_DIR/login.json")"
AUTH_HEADER="$TMP_DIR/auth_headers.txt"
{
  printf 'Authorization: Bearer %s\n' "$TOKEN"
  printf 'Content-Type: application/json\n'
} > "$AUTH_HEADER"

curl_json() {
  curl -s "$@" -H @"$AUTH_HEADER"
}

curl_json "$BASE_URL/api/epcProjects:list?pageSize=200" -o "$TMP_DIR/projects.json"
PROJECT_ID="$(node -e '
const fs=require("fs");
const data=JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data || [];
const row=data.find((item)=>item.code==="UNERVEN-DEV-001");
process.stdout.write(row ? String(row.id) : "");
' "$TMP_DIR/projects.json")"

if [ -z "$PROJECT_ID" ]; then
  curl_json -X POST "$BASE_URL/api/epcProjects:create" -o "$TMP_DIR/project_create.json" --data "$(node -e '
console.log(JSON.stringify({
  code:"UNERVEN-DEV-001",
  name:"UNERVEN 可再生能源电站现代化与自动化改造项目",
  contractor:"国内总包方",
  owner:"UNERVEN",
  country:"委内瑞拉",
  phase:"澄清拆包",
  status:"进行中"
}))
')"
  PROJECT_ID="$(node -e 'const fs=require("fs"); process.stdout.write(String(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data.id))' "$TMP_DIR/project_create.json")"
fi

find_task_id() {
  local title="$1"
  curl_json "$BASE_URL/api/epcTasks:list?pageSize=300" -o "$TMP_DIR/tasks.json"
  PROJECT_ID="$PROJECT_ID" TITLE="$title" node -e '
const fs=require("fs");
const projectId=Number(process.env.PROJECT_ID);
const title=process.env.TITLE;
const data=JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data || [];
const row=data.find((item)=>item.projectId===projectId && item.title===title);
process.stdout.write(row ? String(row.id) : "");
' "$TMP_DIR/tasks.json"
}

ensure_task() {
  local title="$1"
  local task_type="$2"
  local priority="$3"
  local description="$4"
  local task_id
  task_id="$(find_task_id "$title")"
  if [ -z "$task_id" ]; then
    curl_json -X POST "$BASE_URL/api/epcTasks:create" -o "$TMP_DIR/task_create.json" --data "$(node -e '
const [projectId, taskType, title, priority, description] = process.argv.slice(1);
console.log(JSON.stringify({
  projectId: Number(projectId),
  taskType,
  title,
  description,
  status: "待处理",
  priority,
  assigneeId: 1
}));
	' "$PROJECT_ID" "$task_type" "$title" "$priority" "$description")"
    task_id="$(node -e 'const fs=require("fs"); process.stdout.write(String(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data.id))' "$TMP_DIR/task_create.json")"
    CREATED_TASKS=$((CREATED_TASKS + 1))
  fi
  printf '%s' "$task_id"
}

todo_exists() {
  local task_id="$1"
  local title="$2"
  curl_json "$BASE_URL/api/epcTodoItems:list?pageSize=500" -o "$TMP_DIR/todos.json"
  TASK_ID="$task_id" TITLE="$title" node -e '
const fs=require("fs");
const taskId=Number(process.env.TASK_ID);
const title=process.env.TITLE;
const data=JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data || [];
const row=data.find((item)=>item.taskId===taskId && item.title===title);
process.stdout.write(row ? "yes" : "");
' "$TMP_DIR/todos.json"
}

ensure_todo() {
  local task_id="$1"
  local title="$2"
  local instruction="$3"
  if [ -z "$(todo_exists "$task_id" "$title")" ]; then
    curl_json -X POST "$BASE_URL/api/epcTodoItems:create" -o /dev/null --data "$(node -e '
const [taskId, title, instruction] = process.argv.slice(1);
console.log(JSON.stringify({
  taskId: Number(taskId),
  assigneeId: 1,
  title,
  instruction,
  status: "待处理"
}));
	' "$task_id" "$title" "$instruction")"
    CREATED_TODOS=$((CREATED_TODOS + 1))
  fi
}

CREATED_TASKS=0
CREATED_TODOS=0

t="$(ensure_task 'S0 输入接收与资料基线建立' '总包澄清' '高' '确认项目资料版本、BOM 原始表、图纸、总包输入资料和当前缺口，建立系统基线。')"
ensure_todo "$t" '登记 BOM、图纸、机会表和总包资料版本' '把所有外部输入资料登记到文件资料表，标明来源、版本、日期和缺口。'
ensure_todo "$t" '梳理资料缺口清单' '列出缺图、缺规格、缺数量、缺标准、缺品牌等问题，转入澄清清单。'

t="$(ensure_task 'S1 范围识别与总包澄清' '总包澄清' '高' '识别可供范围、不可供范围、技术疑问和商务边界，形成可跟踪澄清项。')"
ensure_todo "$t" '建立总包澄清问题清单' '按技术、商务、范围边界、交付要求分类录入澄清问题。'
ensure_todo "$t" '标记影响报价的关键澄清' '把影响价格、交期、供货边界的问题标为高优先级。'

t="$(ensure_task 'S2 拆包与采购策略确认' '拆包' '高' '按专业、系统、供应链、交付批次和询价可执行性拆分供货包。')"
ensure_todo "$t" '生成第一版供货包清单' '按建材、机电设备、成套系统、备品备件等维度拆包。'
ensure_todo "$t" '确认每个供货包的责任人和优先级' '为每个供货包指定负责人、报价截止日、状态和范围摘要。'

t="$(ensure_task 'S3 询价包准备' '询价' '高' '形成供应商可响应的 RFQ 文件包和报价模板，避免供应商因资料不清无法报价。')"
ensure_todo "$t" '准备 RFQ 模板和报价字段' '统一价格、税率、交期、有效期、付款条件、偏差说明等字段。'
ensure_todo "$t" '整理技术附件和商务条款' '把图纸、规格、标准、包装、运输、质保要求放入询价包。'

t="$(ensure_task 'S4 询价发出与供应商催报' '询价' '普通' '跟单发出询价、记录发送日期、供应商反馈和催报动作。')"
ensure_todo "$t" '发送询价并登记供应商反馈' '每个供应商建立询价记录，记录联系人、发送日期和截止日。'
ensure_todo "$t" '每日跟进未回复供应商' '对逾期未回供应商标记无响应或继续催报，保留沟通记录。'

t="$(ensure_task 'S5 报价接收与合规检查' '报价汇总' '高' '检查报价金额、币种、税率、交期、有效期、偏差、附件和范围完整性。')"
ensure_todo "$t" '录入供应商报价和附件' '把金额、交期、有效期、条款、偏差、附件来源录入报价表。'
ensure_todo "$t" '检查报价完整性' '缺价格、缺交期、缺有效期、缺技术偏差说明的报价不得进入推荐。'

t="$(ensure_task 'S6 技术商务评审与推荐' '报价汇总' '高' '形成技术可接受、商务可谈判、风险可说明的推荐方案。')"
ensure_todo "$t" '技术偏差评审' '确认型号替代、参数偏差、品牌替代、成套边界和售后边界。'
ensure_todo "$t" '商务比价和供应商推荐' '比较价格、付款、交期、质保、供应商可靠性，标记推荐和备选。'

t="$(ensure_task 'S7 对总包报价包提交' '商务跟进' '高' '向总包提交报价总表、范围说明、假设条件、例外项、待澄清问题和风险提示。')"
ensure_todo "$t" '生成对总包报价包' '汇总供货包价格、交期、有效期、包含项、排除项和假设条件。'
ensure_todo "$t" '商务提交并登记沟通记录' '记录发送时间、接收人、反馈期限和后续跟进动作。'

t="$(ensure_task 'S8 总包反馈与二轮调整' '商务跟进' '普通' '处理总包议价、改范围、补资料、品牌替代、交期压缩等反馈。')"
ensure_todo "$t" '登记总包反馈并分类' '按议价、技术澄清、范围变更、交期调整、资料补充分类。'
ensure_todo "$t" '触发二轮询价或二轮澄清' '需要供应商重新确认的内容生成新的跟单待办。'

t="$(ensure_task 'S9 成交后采购执行跟进' '交付批次' '普通' '进入订单、排产、催交、质检、包装和国内发运准备。')"
ensure_todo "$t" '建立采购执行节点' '记录订单、预付款、排产、验货、包装、发货等节点。'
ensure_todo "$t" '识别长周期和非标风险' '对非标设备、长周期件、需图纸确认件建立催交节奏。'

t="$(ensure_task 'S10 国内交付与资料归档' '交付批次' '普通' '完成国内交付批次跟踪、签收、资料归档和供应商评价。')"
ensure_todo "$t" '维护交付批次和物流信息' '记录批次号、计划日期、实际日期、物流单号和签收状态。'
ensure_todo "$t" '归档交付资料和供应商评价' '归档合格证、检测报告、装箱单、签收记录和供应商评价。'

printf '{\n'
printf '  "projectId": %s,\n' "$PROJECT_ID"
printf '  "createdTasks": %s,\n' "$CREATED_TASKS"
printf '  "createdTodos": %s,\n' "$CREATED_TODOS"
printf '  "templateTasks": 11,\n'
printf '  "templateTodos": 22\n'
printf '}\n'
