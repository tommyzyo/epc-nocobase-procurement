# NocoBase EPC 本地开发说明

## 本地服务

NocoBase 已初始化为本地 env：

```bash
epcdeliveryapp
```

访问地址：

```bash
http://127.0.0.1:13000
```

开发管理员账号：

```bash
admin
```

> 不要把本地开发密码提交到仓库。复制根目录 `.env.example` 为 `.env`，再填入你自己的本地密码。

## 环境变量

从仓库根目录加载本地配置：

```bash
cp .env.example .env
set -a
source .env
set +a
```

## 固定 Node 版本

当前 NocoBase 源码要求按项目 `.node-version` 使用 Node 22。不要直接用全局 `node v25.9.0` 启动，否则会触发依赖兼容错误。

如果本机默认 Node 不是 22，可在 `.env` 中配置 `NODE22_BIN_DIR` 后加载到 PATH：

```bash
[ -n "${NODE22_BIN_DIR:-}" ] && export PATH="$NODE22_BIN_DIR:$PATH"
```

启动应用：

```bash
nb app start -e epcdeliveryapp --yes --port 13000
```

停止应用：

```bash
nb app stop -e epcdeliveryapp --yes
```

查看 env：

```bash
nb env list
```

## 目录

NocoBase CLI 创建的实际运行源码目录由本机安装位置决定。不要把运行源码目录或本机绝对路径写死到开源仓库。

```bash
nocobase_epc/nocobase_source
```

这是工作区内额外保留的 NocoBase 源码镜像，用于阅读源码和后续比对。

## 业务实施文档

详见：

```bash
nocobase_epc/EPC_NocoBase_Implementation_Plan.md
```

详细开发需求：

```bash
nocobase_epc/DEVELOPMENT_REQUIREMENTS.md
```

后续 agent 交接说明：

```bash
nocobase_epc/AGENT_HANDOFF.md
```

GitHub 开源发布检查清单：

```bash
nocobase_epc/OPEN_SOURCE_RELEASE_CHECKLIST.md
```

采购协作 SOP：

```bash
nocobase_epc/EPC_Procurement_SOP.md
```

原生插件整合策略：

```bash
nocobase_epc/NocoBase_Native_Plugin_Integration.md
```

三类角色权限矩阵：

```bash
nocobase_epc/EPC_Role_Permission_Matrix.md
```

ACL payload 草案：

```bash
nocobase_epc/acl_payloads/
```

## SOP 任务模板种子脚本

把 EPC 采购 SOP 的 11 个标准主任务和 22 个个人待办写入当前 NocoBase 项目：

```bash
bash nocobase_epc/scripts/seed_sop_tasks.sh
```

脚本是幂等的，重复运行不会重复创建同名主任务和待办。默认写入项目编号：

```bash
UNERVEN-DEV-001
```

## 角色和示例账号

创建三类业务角色和账号：

```bash
bash nocobase_epc/scripts/seed_roles_accounts.sh
```

本地开发账号：

| 用户名 | 角色 | 密码来源 |
| --- | --- | --- |
| `tech_support` | 技术支持 | `TECH_SUPPORT_PASSWORD` |
| `commercial` | 商务 | `COMMERCIAL_PASSWORD` |
| `expeditor` | 跟单 | `EXPEDITOR_PASSWORD` |

`tech_support` 同时被分配到 NocoBase `admin` 角色，用于后续管理账号和配置页面。上线前必须替换所有本地开发密码。

## 示例采购数据

写入第一批供货包、供应商、询价和总包澄清样例：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/seed_sample_procurement_data.sql
```

该 SQL 可重复执行，不会重复创建同一批样例数据。

## 工作台页面蓝图

已创建 NocoBase 左侧菜单分组：

```bash
EPC 采购协作
```

当前包含 7 个页面：

- 项目总览
- 管理驾驶舱
- 主任务台
- 个人待办
- 拆包与询价
- 商务沟通台
- BOM 明细

页面蓝图保存在：

```bash
nocobase_epc/workbench_blueprints/
```

一键核验当前本地环境：

```bash
bash nocobase_epc/scripts/verify_epc_state.sh
```

## 导入机会表 BOM

把 `outputs/可供产品机会表.xlsx` 的 13 个机会供货包和 800 行机会明细导入 NocoBase：

```bash
python3 nocobase_epc/scripts/import_opportunity_bom.py \
  --source outputs/可供产品机会表.xlsx
```

导入映射见：

```bash
nocobase_epc/EPC_BOM_Import_Mapping.md
```

## 生成供货包跟进任务

把导入后的机会供货包转成主任务和个人待办：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/seed_package_followup_tasks.sql
```

## 生成询价计划与状态同步

为每个可询价机会供货包生成 2 条待发送询价记录，并创建占位供应商池：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/seed_inquiry_plan.sql
```

根据询价、报价事实回写供货包、主任务和待办状态：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/sync_procurement_status.sql
```

如只需要根据个人待办状态汇总主任务完成度，可单独执行：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/sync_task_completion_status.sql
```

为个人待办增加跟单外部信息录入字段：

```bash
bash nocobase_epc/scripts/add_todo_external_followup_fields.sh
```

跟单在个人待办中填写外部单位、联系人、反馈摘要、报价金额、交期说明或下次跟进日期后，再执行状态同步，待办会从 `待处理` 自动进入 `进行中`。

当前也已创建一个 NocoBase 原生 Workflow：

```bash
EPC 采购状态同步（SQL节点）
```

它使用 Schedule 触发器和 SQL 节点承接上述状态回写逻辑。启用状态以 `verify_epc_state.sh` 和 NocoBase Workflow 后台为准；生产启用前应先手工测试 SQL 节点。

## 进度汇总视图

创建项目看板、供货包进度、人员负载和主任务完成度汇总视图：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/create_progress_views.sql
```

主任务台已增加 `任务完成度看板`，数据来自 `epc_v_task_completion` / `epcTaskCompletion`，用于监控主任务数、待办数、逾期数、主任务完成率和待办提交率。

SQL view 集合需要配置 `filterTargetKey`，否则 NocoBase 表格的查看动作会报错：

```bash
PGPASSWORD="$NOCOBASE_DB_PASSWORD" "$PSQL" \
  -h "$NOCOBASE_DB_HOST" -U "$NOCOBASE_DB_USER" -d "$NOCOBASE_DB_NAME" \
  -v ON_ERROR_STOP=1 \
  -f nocobase_epc/scripts/set_view_collection_filter_target_keys.sql
```
