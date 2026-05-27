# GitHub 开源发布检查清单

本项目准备放入 GitHub 开源仓库时，必须先完成本清单。目标是让其他 agent 能继续开发，同时避免把本地密码、客户资料或大体积无关源码直接公开。

## 1. 推荐仓库结构

建议开源仓库只保留 EPC 二开相关内容：

```text
.
├── README.md
├── LICENSE
├── nocobase_epc/
│   ├── DEVELOPMENT_REQUIREMENTS.md
│   ├── AGENT_HANDOFF.md
│   ├── EPC_Procurement_SOP.md
│   ├── EPC_Role_Permission_Matrix.md
│   ├── NocoBase_Native_Plugin_Integration.md
│   ├── workbench_blueprints/
│   ├── view_collection_payloads/
│   ├── scripts/
│   ├── acl_payloads/
│   └── plugin-delivery-src/
└── .gitignore
```

不建议直接提交：

- `nocobase_epc/nocobase_source/`：这是 NocoBase 上游源码镜像，体积大，且应通过官方仓库引用。
- 本地数据库文件或数据库 dump。
- 客户原始 BOM、图纸、报价单、总包文件。
- `.env`、`storage/`、`node_modules/`、日志、缓存。

如果确实需要保留 NocoBase 源码关系，建议在 README 中写明上游仓库和版本，而不是把完整源码镜像提交进业务仓库。

## 2. Secret 和敏感信息处理

开源前必须替换或移除：

- PostgreSQL 用户名和密码。
- NocoBase `APP_KEY`。
- 管理员账号密码。
- 三类默认开发账号密码。
- 飞书 Webhook。
- 飞书 App ID、App Secret、Encrypt Key、Verification Token。
- VPS IP、SSH 用户、私钥路径。
- 真实客户名称、联系人、电话、邮箱、报价金额。

建议做法：

- 文档中保留示例值，例如 `POSTGRES_PASSWORD=change-me`。
- 新增 `.env.example`，不要提交 `.env`。
- 生产部署时通过服务器环境变量或 secret manager 注入。

## 3. 数据脱敏

如果需要开源样例数据：

- 项目名称使用 `UNERVEN-DEV-001` 或 `DEMO-EPC-001`。
- 总包方使用 `示例总包方`。
- 供应商使用 `示例供应商 A/B/C`。
- 电话、邮箱使用无效示例。
- 报价金额使用虚拟数据。
- 图纸、BOM、合同、报价附件不要上传真实文件。

## 4. 建议新增的根目录 `.gitignore`

```gitignore
# secrets
.env
.env.*
!.env.example
*.pem
*.key
*.p12
*.crt
*.token

# local runtime
node_modules/
storage/
logs/
*.log
.DS_Store

# databases and backups
*.sqlite
*.sqlite3
*.db
*.dump
*.backup
*.bak
*.sql.gz

# generated/runtime source mirrors
nocobase_epc/nocobase_source/

# customer/private artifacts
outputs/
tmp/
cad源文件dxf2010/
epc_delivery_platform/
*.pdf
*.xlsx
*.xls
*.docx
*.pptx

# local screenshots
*.png
*.jpg
*.jpeg
```

如果你需要公开演示截图或示例 Excel，应放入专门的 `examples/` 目录，并确认已经脱敏。

## 5. GitHub Issue 标签建议

| 标签 | 用途 |
| --- | --- |
| `priority:P0` | 阻塞试用或上线 |
| `priority:P1` | 重要增强 |
| `priority:P2` | 后续优化 |
| `module:auth` | 登录、账号、角色 |
| `module:acl` | 数据权限 |
| `module:workflow` | 工作流和状态同步 |
| `module:feishu` | 飞书集成 |
| `module:ui` | NocoBase 页面 |
| `module:data-model` | 数据模型 |
| `module:deployment` | VPS、域名、备份 |

## 6. GitHub Milestone 建议

1. `M1 internal-demo`：内部演示版。
2. `M2 internal-trial`：内部试用版。
3. `M3 procurement-closed-loop`：采购闭环版。
4. `M4 feishu-integration`：飞书通知版。
5. `M5 production-deploy`：生产部署版。

## 7. PR 合并规则建议

每个 PR 必须说明：

- 修改了哪些模块。
- 是否修改数据模型。
- 是否修改页面蓝图。
- 是否修改权限。
- 是否需要运行迁移脚本。
- 验证命令和结果。

最小验证：

```bash
bash nocobase_epc/scripts/verify_epc_state.sh
```

涉及页面：

- 浏览器打开对应页面。
- 检查无 `渲染失败`。
- 检查 console 无 error。

涉及 SQL：

- 本地执行 SQL。
- 说明是否幂等。
- 说明是否会修改已有业务数据。

## 8. 开源前最终检查命令

```bash
find . -type f \
  -not -path './.git/*' \
  -not -path './nocobase_epc/nocobase_source/*' \
  -not -path './node_modules/*' \
  -print | sort
```

建议再人工搜索敏感词：

```bash
rg -n "password|secret|token|webhook|APP_KEY|PGPASSWORD|APP_SECRET|PRIVATE_KEY" .
```

如果这些词只出现在安全说明或 `.env.example` 中，可以保留；如果出现在真实配置、脚本、日志或文档命令中，应替换。

## 9. 发布前必须完成

- [ ] 新建根目录 `.gitignore`。
- [ ] 新建 `LICENSE`。
- [ ] 把真实客户资料移出仓库。
- [ ] 把本地密码替换为示例变量。
- [ ] 确认不提交 `nocobase_source/`。
- [ ] 确认不提交数据库 dump。
- [ ] 更新 README 的安装方式。
- [ ] 运行 secret 搜索。
- [ ] 运行 `verify_epc_state.sh`。
- [ ] 用三类账号完成一次登录验证。
