# NocoBase 原生插件整合策略

## 原则

本系统优先复用 NocoBase 已启用的原生插件，二次开发只保留 EPC 采购业务表、机会表导入映射、少量专用状态规则和部署脚本。

## 当前已启用并可直接使用的能力

| 系统模块 | 优先使用的 NocoBase 插件 | 用法 |
| --- | --- | --- |
| 任务自动化 | Workflow、Workflow: SQL node、Workflow: Schedule | 用定时工作流执行采购状态回写；后续把询价、报价、审批事件拆成数据表事件工作流。 |
| 批量状态同步 | Workflow: SQL node | 先承接 `sync_procurement_status.sql`，避免过早写自定义服务。 |
| 询价/报价数据维护 | Action: Import records、Action: Export records、Action: Batch update、Action: Batch edit | 供应商报价、BOM 明细、询价结果优先走导入导出和批量编辑。 |
| 项目进度可视化 | Data visualization、Kanban、Gantt、Calendar | 管理驾驶舱和主任务台先用 SQL view + 表格；主任务台已接入任务完成度看板，后续可增加图表、供货包看板、交付批次甘特图。 |
| 文件资料 | File manager、Office File Previewer | 图纸、报价单、供应商附件和总包往来文件统一挂到 `epcDocuments`。 |
| 角色权限 | Access control | 三类角色使用 NocoBase ACL 控制菜单、数据动作和系统配置权限。 |
| 站内提醒 | Notification manager、Notification: In-app message | 报价到期、澄清待回复、技术审核待处理用站内通知。 |
| 后续 AI 辅助 | AI employees、AI: MCP server | 后续可用于 BOM 归类、询价邮件草稿、总包澄清摘要，不作为当前 MVP 必需项。 |

## 已落地的原生工作流

已创建一个 NocoBase Workflow：

| 字段 | 值 |
| --- | --- |
| 标题 | `EPC 采购状态同步（SQL节点）` |
| 触发器 | `schedule` |
| 频率 | 每 30 分钟 |
| 状态 | 以 `verify_epc_state.sh` 和 NocoBase Workflow 后台为准 |
| 节点 | `sql` |
| SQL 来源 | `nocobase_epc/scripts/sync_procurement_status.sql` |

该工作流目前只作为可检查的自动化骨架。启用前应先在测试数据上执行一次节点测试，确认 SQL 节点支持当前多语句事务写法；如果节点测试失败，再把 SQL 拆成 3 个独立 SQL 节点：供货包状态、主任务状态、个人待办状态。

## 下一步原生插件路线

1. 权限细化：技术支持保留配置和账号管理能力；商务聚焦项目总览、商务沟通台、管理驾驶舱；跟单聚焦个人待办、拆包与询价、BOM 明细。
2. Workflow 拆分：把状态同步从一个 SQL 节点逐步拆成数据表事件工作流，例如询价状态变化、报价新增、待办提交。
3. 页面升级：用 Kanban 表达供货包状态列，用 Gantt 表达交付批次计划，用 Data visualization 表达询价覆盖率、报价完成率、逾期待办。
4. 文件闭环：把图纸、报价单、技术澄清、总包反馈全部落到 `epcDocuments`，并在相关供货包/询价/报价页面显示附件。
5. 导入导出闭环：用导入插件承接供应商报价回填模板，用导出插件生成给总包的报价汇总基础表。
