# EPC BOM/机会表导入映射

## 第一版导入源

导入源文件：

```text
outputs/可供产品机会表.xlsx
```

使用工作表：

- `机会明细`：导入 `epcBomItems` 和 `epcPackageItems`
- `供货包汇总`：导入/更新 `epcSupplyPackages`

## 字段映射

### `机会明细` -> `epcBomItems`

| Excel 列 | NocoBase 字段 | 说明 |
| --- | --- | --- |
| 专业 | `discipline` | 专业来源 |
| 系统/分部 | `systemName` | 系统或分部 |
| 原序号 | `itemCode` | 原 BOM 序号 |
| 项目名称 | `itemName` | 物料/设备名称 |
| 规格型号或技术参数 | `specification` | 技术参数 |
| 单位 | `unit` | 计量单位 |
| 工程量估算 | `quantity` | 数量，优先使用估算量 |
| 优先级 | `supplyAvailability` | A=可供，B=待判断，C=需澄清 |
| 供货包、分类、风险等 | `rawData` / `notes` | 保留完整业务判断 |

幂等键：

```text
sourceRowId = OPP-<Excel行号>
```

### `供货包汇总` -> `epcSupplyPackages`

| Excel 列 | NocoBase 字段 | 说明 |
| --- | --- | --- |
| 供货包 | `packageName` | 供货包名称 |
| 自动生成 | `packageCode` | `OPP-PKG-001` 起 |
| 涉及专业 | `discipline` | 多专业文本 |
| BOM行数 | `bomItemCount` | 初始统计，导入后按关联明细回写 |
| 推进建议、主要风险、典型产品 | `scopeSummary` | 供货范围摘要 |
| A/B/C 项数量 | `priority` / `status` | 含 A/B 项的包进入待询价；仅 C 项先待拆包确认 |

## 当前策略

第一阶段导入不直接删除或覆盖原始样例数据。后续若要把样例数据清掉，应单独做清理脚本，避免误删真实录入。
