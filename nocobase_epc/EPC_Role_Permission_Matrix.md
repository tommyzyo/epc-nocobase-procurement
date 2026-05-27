# EPC 三类角色权限矩阵

## 当前状态

当前三类业务角色均已创建：

| 角色 | 用户 | 当前角色能力概况 |
| --- | --- | --- |
| 技术支持 | `tech_support` | 同时拥有 `technical_support`、`member`、`admin`，可做系统配置和账号管理。 |
| 商务 | `commercial` | 拥有 `commercial`、`member`，当前可访问 EPC 菜单下 6 个页面，已隐藏 `拆包与询价`。 |
| 跟单 | `expeditor` | 拥有 `expeditor`、`member`，当前可访问 EPC 菜单下 6 个页面，已隐藏 `商务沟通台`。 |

当前商务和跟单角色的数据动作策略偏宽，均含 `view/create/update`。MVP 阶段便于调试，但上线前应改成按业务集合分配独立权限。

## 推荐页面权限

| 页面 | 技术支持 | 商务 | 跟单 | 说明 |
| --- | --- | --- | --- | --- |
| 项目总览 | 可见 | 可见 | 可见 | 统一查看项目状态。 |
| 管理驾驶舱 | 可见 | 可见 | 可见 | 只读指标页，三类角色都可查看。 |
| 主任务台 | 可见/编辑 | 可见 | 可见 | 商务和跟单看主进度，技术支持负责调整主任务。 |
| 个人待办 | 可见/编辑 | 可见/编辑本人 | 可见/编辑本人 | 每个账号处理自己的 todo。 |
| 拆包与询价 | 可见/编辑 | 隐藏 | 可见/编辑 | 跟单主用；商务通过主任务台和驾驶舱看进度。 |
| 商务沟通台 | 可见/编辑 | 可见/编辑 | 隐藏 | 商务主用；跟单通过任务和询价页接收结果。 |
| BOM 明细 | 可见/编辑 | 可见 | 可见/编辑 | 技术支持和跟单可维护，商务主要查看报价范围。 |

## 推荐数据权限

| 集合 | 技术支持 | 商务 | 跟单 |
| --- | --- | --- | --- |
| `epcProjects` | 全量增改查 | 查看/更新商务字段 | 查看 |
| `epcBomItems` | 全量增改查 | 查看 | 查看/更新机会状态、备注 |
| `epcSupplyPackages` | 全量增改查 | 查看/更新报价跟进字段 | 查看/更新询价执行字段 |
| `epcPackageItems` | 全量增改查 | 查看 | 查看/维护 |
| `epcClarifications` | 全量增改查 | 全量增改查 | 查看/补充执行信息 |
| `epcTasks` | 全量增改查 | 查看/更新商务相关任务 | 查看/更新本人任务 |
| `epcTodoItems` | 全量增改查 | 查看/更新本人待办 | 查看/更新本人待办 |
| `epcSuppliers` | 全量增改查 | 查看 | 全量增改查 |
| `epcInquiries` | 全量增改查 | 查看/更新商务状态 | 全量增改查 |
| `epcQuotes` | 全量增改查 | 全量增改查 | 创建/更新供应商报价信息 |
| `epcDeliveryBatches` | 全量增改查 | 查看 | 查看/更新交付执行字段 |
| `epcDocuments` | 全量增改查 | 上传/查看商务文件 | 上传/查看询价与交付文件 |
| `epcTaskCompletion` | 查看 | 查看 | 查看 |

## 上线前收紧顺序

1. 保留技术支持的 `admin` 能力，用于账号审批和页面配置。
2. 商务和跟单先收紧菜单范围，再收紧数据动作。
3. 数据权限先按集合动作控制；字段级权限在业务字段稳定后再细分。
4. 本人待办、本人任务需要用 NocoBase scope 绑定当前用户；MVP 阶段可先保留全量查看，避免协作信息割裂。
5. 所有 ACL 写入后必须用 `commercial` 和 `expeditor` 两个账号分别登录回归测试。

## 建议的下一次 ACL 写入

第一步只收紧菜单，不动数据，已执行：

- 技术支持：保留 7 个页面。
- 商务：保留 `项目总览`、`管理驾驶舱`、`主任务台`、`个人待办`、`商务沟通台`、`BOM 明细`。
- 跟单：保留 `项目总览`、`管理驾驶舱`、`主任务台`、`个人待办`、`拆包与询价`、`BOM 明细`。

第二步再按集合动作收紧数据权限。

菜单 ACL payload 保存在：

```bash
nocobase_epc/acl_payloads/
```

数据权限 draft payload 已生成但尚未写入角色：

```bash
nocobase_epc/acl_payloads/commercial_data_permissions.draft.json
nocobase_epc/acl_payloads/expeditor_data_permissions.draft.json
```

生成脚本：

```bash
nocobase_epc/scripts/generate_data_acl_payloads.py
```

写入前需要先确认两点：

1. 是否同步把商务、跟单角色的全局 `strategy` 从 `view/create/update` 收紧为只读或空策略。
2. 是否接受当前 draft 使用 `scopeKey=all`，也就是先做集合级动作控制，暂不做“本人待办/本人任务”范围过滤。
