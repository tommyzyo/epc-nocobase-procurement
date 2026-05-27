#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${NOCOBASE_URL:-http://127.0.0.1:13000}"
ACCOUNT="${NOCOBASE_ACCOUNT:-admin}"
PASSWORD="${NOCOBASE_PASSWORD:?Set NOCOBASE_PASSWORD or source .env before running this script}"
DB_HOST="${NOCOBASE_DB_HOST:-127.0.0.1}"
DB_NAME="${NOCOBASE_DB_NAME:-epc_nocobase}"
DB_USER="${NOCOBASE_DB_USER:-nocobase}"
DB_PASSWORD="${NOCOBASE_DB_PASSWORD:?Set NOCOBASE_DB_PASSWORD or source .env before running this script}"
PSQL="${PSQL:-psql}"
TECH_SUPPORT_PASSWORD="${TECH_SUPPORT_PASSWORD:?Set TECH_SUPPORT_PASSWORD or source .env before running this script}"
COMMERCIAL_PASSWORD="${COMMERCIAL_PASSWORD:?Set COMMERCIAL_PASSWORD or source .env before running this script}"
EXPEDITOR_PASSWORD="${EXPEDITOR_PASSWORD:?Set EXPEDITOR_PASSWORD or source .env before running this script}"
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

fetch_roles() {
  curl_json "$BASE_URL/api/roles:list?pageSize=100" -o "$TMP_DIR/roles.json"
}

role_exists() {
  local name="$1"
  ROLE_NAME="$name" node -e '
const fs=require("fs");
const data=JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data || [];
process.stdout.write(data.some((item)=>item.name===process.env.ROLE_NAME) ? "yes" : "");
' "$TMP_DIR/roles.json"
}

ensure_role() {
  local name="$1"
  local title="$2"
  local description="$3"
  fetch_roles
  if [ -z "$(role_exists "$name")" ]; then
    curl_json -X POST "$BASE_URL/api/roles:create" -o /dev/null --data "$(node -e '
const [name, title, description] = process.argv.slice(1);
console.log(JSON.stringify({
  name,
  title,
  description,
  strategy: { actions: ["view", "create", "update"] },
  default: false,
  hidden: false,
  allowConfigure: false,
  allowNewMenu: true,
  allowNewMobileMenu: false,
  allowNewAiEmployee: false,
  snippets: ["!pm", "!pm.*"]
}));
' "$name" "$title" "$description")"
    CREATED_ROLES=$((CREATED_ROLES + 1))
  fi
}

fetch_users() {
  curl_json "$BASE_URL/api/users:list?pageSize=100" -o "$TMP_DIR/users.json"
}

user_id_by_username() {
  local username="$1"
  USERNAME="$username" node -e '
const fs=require("fs");
const data=JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data || [];
const row=data.find((item)=>item.username===process.env.USERNAME);
process.stdout.write(row ? String(row.id) : "");
' "$TMP_DIR/users.json"
}

ensure_user() {
  local username="$1"
  local nickname="$2"
  local email="$3"
  local password="$4"
  fetch_users
  local user_id
  user_id="$(user_id_by_username "$username")"
  if [ -z "$user_id" ]; then
    curl_json -X POST "$BASE_URL/api/users:create" -o "$TMP_DIR/user_create.json" --data "$(node -e '
const [username, nickname, email, password] = process.argv.slice(1);
console.log(JSON.stringify({
  username,
  nickname,
  email,
  password
}));
' "$username" "$nickname" "$email" "$password")"
    user_id="$(node -e 'const fs=require("fs"); process.stdout.write(String(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data.id))' "$TMP_DIR/user_create.json")"
  fi
  ENSURED_USER_ID="$user_id"
}

assign_role() {
  local user_id="$1"
  local role_name="$2"
  PGPASSWORD="$DB_PASSWORD" "$PSQL" \
    -h "$DB_HOST" -U "$DB_USER" -d "$DB_NAME" \
    -v ON_ERROR_STOP=1 \
    -c "insert into \"rolesUsers\" (\"createdAt\", \"updatedAt\", \"default\", \"roleName\", \"userId\") values (now(), now(), false, '$role_name', $user_id) on conflict (\"roleName\", \"userId\") do nothing;" >/dev/null
}

CREATED_ROLES=0
INITIAL_USER_COUNT="$(curl_json "$BASE_URL/api/users:list?pageSize=100" | node -e 'let s="";process.stdin.on("data",d=>s+=d);process.stdin.on("end",()=>process.stdout.write(String(JSON.parse(s).meta.count)))')"

ensure_role technical_support 技术支持 项目技术支持与系统管理角色
ensure_role commercial 商务 对外总包沟通与报价跟进角色
ensure_role expeditor 跟单 供应商询价与采购执行跟进角色

ensure_user tech_support 技术支持 tech_support@epc.local "$TECH_SUPPORT_PASSWORD"
TECH_ID="$ENSURED_USER_ID"
ensure_user commercial 商务 commercial@epc.local "$COMMERCIAL_PASSWORD"
COMMERCIAL_ID="$ENSURED_USER_ID"
ensure_user expeditor 跟单 expeditor@epc.local "$EXPEDITOR_PASSWORD"
EXPEDITOR_ID="$ENSURED_USER_ID"

assign_role "$TECH_ID" technical_support
assign_role "$TECH_ID" admin
assign_role "$COMMERCIAL_ID" commercial
assign_role "$EXPEDITOR_ID" expeditor

FINAL_USER_COUNT="$(curl_json "$BASE_URL/api/users:list?pageSize=100" | node -e 'let s="";process.stdin.on("data",d=>s+=d);process.stdin.on("end",()=>process.stdout.write(String(JSON.parse(s).meta.count)))')"
CREATED_USERS=$((FINAL_USER_COUNT - INITIAL_USER_COUNT))

printf '{\n'
printf '  "createdRoles": %s,\n' "$CREATED_ROLES"
printf '  "createdUsers": %s,\n' "$CREATED_USERS"
printf '  "accounts": [\n'
printf '    {"username": "tech_support", "role": "技术支持"},\n'
printf '    {"username": "commercial", "role": "商务"},\n'
printf '    {"username": "expeditor", "role": "跟单"}\n'
printf '  ]\n'
printf '}\n'
