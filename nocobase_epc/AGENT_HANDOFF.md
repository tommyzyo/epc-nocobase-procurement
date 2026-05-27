# Agent 交接说明

本文档用于让后续 Codex、Claude Code、Cursor、GitHub Copilot Agent 或其他开发 agent 接手 EPC 采购协作系统。

## 1. 当前项目状态

本项目是 NocoBase 二次开发项目，核心业务文件集中在：

```text
nocobase_epc/
```

当前本地 NocoBase 运行环境：

```text
env: epcdeliveryapp
url: http://127.0.0.1:13000
```

Node 版本要求：

```bash
[ -n "${NODE22_BIN_DIR:-}" ] && export PATH="$NODE22_BIN_DIR:$PATH"
```

启动：

```bash
nb app start -e epcdeliveryapp --yes --port 13000
```

停止：

```bash
nb app stop -e epcdeliveryapp --yes
```

运行脚本前先从仓库根目录加载本地环境变量：

```bash
set -a
source .env
set +a
```

## 2. 重要目录

| 路径 | 用途 |
| --- | --- |
| `workbench_blueprints/` | NocoBase 工作台页面蓝图 |
| `view_collection_payloads/` | SQL view 集合和页面元数据 |
| `scripts/` | 初始化、导入、同步、校验脚本 |
| `acl_payloads/` | 角色和数据权限 payload 草案 |
| `plugin-delivery-src/` | EPC NocoBase 插件源码草案 |
| `nocobase_source/` | NocoBase 源码镜像，仅用于阅读和比对 |

## 3. 核心文档阅读顺序

1. `README.md`：本地运行和脚本入口。
2. `DEVELOPMENT_REQUIREMENTS.md`：完整开发需求和优先级。
3. `EPC_Procurement_SOP.md`：业务 SOP。
4. `EPC_Role_Permission_Matrix.md`：角色权限矩阵。
5. `NocoBase_Native_Plugin_Integration.md`：原生插件复用策略。
6. `OPEN_SOURCE_RELEASE_CHECKLIST.md`：开源发布前检查。

## 4. 当前页面

NocoBase 菜单组：

```text
EPC 采购协作
```

页面：

| 页面 | schemaUid | 用途 |
| --- | --- | --- |
| 项目总览 | `yy19l1xxlqz` | 项目基础信息和入口 |
| 主任务台 | `qlep5muckig` | 主任务、完成度看板 |
| 个人待办 | `tq5yp11hdu8` | 成员任务清单和外部反馈录入 |
| 拆包与询价 | `xfmk73qrqjy` | 供货包、询价、报价、供应商 |
| 管理驾驶舱 | `z0r3ctfc990` | 进度、人员负载、项目看板 |

还有 `商务沟通台` 和 `BOM 明细` 页面，schemaUid 可通过 `verify_epc_state.sh` 或 NocoBase 页面读回确认。

## 5. 数据基线

当前导入数据：

- 13 个机会供货包。
- 800 行 BOM 明细。
- 800 条供货包明细关联。
- 27 条询价记录。
- 24 个主任务。
- 48 个个人待办。

一键校验：

```bash
bash nocobase_epc/scripts/verify_epc_state.sh
```

## 6. 修改页面的方式

页面蓝图位于：

```text
nocobase_epc/workbench_blueprints/
```

修改后使用 NocoBase UI Builder 的 `nb-flow-surfaces.mjs apply-blueprint` 写入 live 页面。

示例：

```bash
BODY=$(jq 'del(.navigation) | .mode="replace" | .target={"pageSchemaUid":"xfmk73qrqjy"}' \
  nocobase_epc/workbench_blueprints/04_package_inquiry_workspace.json)

NB_FLOW_SURFACES_BIN="${NB_FLOW_SURFACES_BIN:?Set path to nb-flow-surfaces.mjs}"

[ -n "${NODE22_BIN_DIR:-}" ] && export PATH="$NODE22_BIN_DIR:$PATH"
node "$NB_FLOW_SURFACES_BIN" \
  apply-blueprint \
  --body "$BODY" \
  --collection-metadata nocobase_epc/view_collection_payloads/package_inquiry_collection_metadata.json \
  -e epcdeliveryapp \
  --api-base-url http://127.0.0.1:13000/api \
  -j
```

注意事项：

- 替换页面时，如果出现 block key 冲突，给新 block 使用新的稳定 key。
- SQL view 集合必须有 `filterTargetKey`，否则详情动作可能报错。
- 只读 view 表格不要保留新增、编辑、删除动作。
- 表格中展示关系字段时，NocoBase UI Builder 可能要求配置 `titleField` 和详情 popup。

## 7. 修改数据模型的方式

优先使用 NocoBase 数据建模 API 或插件迁移，不建议直接手工改数据库结构，除非当前只是本地快速验证脚本。

已有脚本：

```text
scripts/add_todo_external_followup_fields.sh
scripts/create_progress_views.sql
scripts/register_task_completion_view_collection.sql
scripts/set_view_collection_filter_target_keys.sql
```

修改模型后必须同步：

- NocoBase collection manager 元数据。
- 页面蓝图使用的 collection metadata。
- README 和开发需求文档。

## 8. 状态同步逻辑

采购状态同步脚本：

```text
scripts/sync_procurement_status.sql
```

个人待办汇总脚本：

```text
scripts/sync_task_completion_status.sql
```

当前还有一个 NocoBase Workflow：

```text
EPC 采购状态同步（SQL节点）
```

如果修改 `sync_procurement_status.sql`，需要同步更新该 Workflow 的 SQL 节点配置。

## 9. 权限现状

已完成：

- 三类业务角色。
- 三类开发账号。
- 菜单级权限。

未正式应用：

- 数据级 ACL。

数据权限 payload 草案：

```text
acl_payloads/commercial_data_permissions.draft.json
acl_payloads/expeditor_data_permissions.draft.json
```

不要在未确认全局权限策略前直接应用数据 ACL 到生产环境。

## 10. 开发优先级

下一批开发建议按顺序：

1. 数据级 ACL 正式落地。
2. 账号注册申请和技术支持审批。
3. 待办提交、审核、驳回闭环。
4. 报价比价表和报价包汇总。
5. 飞书 Webhook 通知。
6. 附件和文件版本管理。
7. VPS 部署脚本和生产初始化文档。

## 11. 每次 PR 的验证清单

- 运行 `bash nocobase_epc/scripts/verify_epc_state.sh`。
- 若改页面，打开对应 NocoBase 页面确认无 `渲染失败`。
- 若改 SQL，同步执行一次脚本并确认无错误。
- 若改权限，用三类账号分别登录验证菜单和数据范围。
- 若改文档，确认 README 入口已更新。
- 若准备开源，运行 secret 检查并确认没有真实密码、Webhook、Token。

## 12. 不要做的事

- 不要提交真实生产数据库、真实客户文件、真实飞书 Webhook。
- 不要把本地开发密码当成生产密码。
- 不要直接删除用户已有数据。
- 不要绕过 NocoBase 元数据只改 PostgreSQL 表结构。
- 不要在没有验证页面的情况下批量替换多个工作台页面。
