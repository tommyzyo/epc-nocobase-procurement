-- EPC procurement sample data for the UNERVEN local NocoBase project.
-- Safe to re-run: rows are matched by packageCode, supplier name, inquiryNo, or clarification subject.

with project as (
  select id from "epcProjects" where code = 'UNERVEN-DEV-001' limit 1
)
insert into "epcSupplyPackages" (
  "createdAt", "updatedAt", "projectId", "packageCode", "packageName", discipline,
  priority, status, "ownerId", "quoteDueDate", "bomItemCount", "estimatedAmount", "scopeSummary",
  "createdById", "updatedById"
)
select now(), now(), project.id, v.package_code, v.package_name, v.discipline,
  v.priority, v.status, v.owner_id, v.quote_due_date::date, v.bom_count, v.estimated_amount, v.scope_summary,
  1, 1
from project
cross join (
  values
    ('PKG-ELE-001', '电气柜及配电设备包', '电气', '高', '询价中', 4, '2026-06-05', 38, 0.00, '低压柜、配电箱、断路器、控制元件及相关附件，需确认电压等级和防护等级。'),
    ('PKG-INS-001', '仪表与传感器包', '仪表', '高', '待询价', 4, '2026-06-07', 64, 0.00, '压力、温度、流量、液位等现场仪表，需确认量程、接口、信号类型和防爆要求。'),
    ('PKG-AUT-001', '自动化控制系统包', '自控', '紧急', '待拆包确认', 2, '2026-06-03', 22, 0.00, 'PLC/SCADA、通讯模块、控制软件、柜内集成和调试边界，需明确海外现场服务是否排除。'),
    ('PKG-MEC-001', '泵阀与机械设备包', '机械', '普通', '待询价', 4, '2026-06-10', 41, 0.00, '泵、阀门、机械附件和备件，需确认材质、介质、扬程、流量和密封要求。'),
    ('PKG-BLD-001', '安装辅材与建材包', '建材', '普通', '待询价', 4, '2026-06-12', 96, 0.00, '桥架、支架、紧固件、防腐材料、包装辅材等，需确认标准、材质等级和损耗率。')
) as v(package_code, package_name, discipline, priority, status, owner_id, quote_due_date, bom_count, estimated_amount, scope_summary)
where not exists (
  select 1 from "epcSupplyPackages" p where p."packageCode" = v.package_code
);

insert into "epcSuppliers" (
  "createdAt", "updatedAt", name, category, "contactName", phone, email, region, rating, notes, "createdById", "updatedById"
)
select now(), now(), v.name, v.category, v.contact_name, v.phone, v.email, v.region, v.rating, v.notes, 1, 1
from (
  values
    ('华东成套电气有限公司', '电气柜/配电箱', '张工', '13800000001', 'sales-ele@example.com', '华东', 4, '适合低压配电和控制柜，需重点确认出口包装。'),
    ('深圳自动化系统集成有限公司', 'PLC/SCADA/控制系统', '李经理', '13800000002', 'sales-auto@example.com', '华南', 4, '具备系统集成能力，软件授权和海外调试边界需单列。'),
    ('江苏仪表科技有限公司', '仪表/传感器', '王工', '13800000003', 'sales-ins@example.com', '华东', 3, '常规仪表响应较快，防爆认证需逐项确认。'),
    ('浙江泵阀制造有限公司', '泵/阀门/机械设备', '陈经理', '13800000004', 'sales-mec@example.com', '华东', 3, '泵阀品类较全，非标材质交期需提前锁定。'),
    ('河北工程辅材供应链有限公司', '建材/安装辅材', '赵经理', '13800000005', 'sales-bld@example.com', '华北', 3, '适合辅材打包询价，需核对国标和包装方式。')
) as v(name, category, contact_name, phone, email, region, rating, notes)
where not exists (
  select 1 from "epcSuppliers" s where s.name = v.name
);

insert into "epcInquiries" (
  "createdAt", "updatedAt", "inquiryNo", status, "followerId", "sentDate", "quoteDueDate",
  "supplierFeedback", "supplierId", "packageId", "createdById", "updatedById"
)
select now(), now(), v.inquiry_no, v.status, 4, v.sent_date::date, v.quote_due_date::date,
  v.feedback, s.id, p.id, 1, 1
from (
  values
    ('RFQ-UNERVEN-ELE-001-A', '已发送', '2026-05-27', '2026-06-05', '已确认收到，等待技术参数补充。', 'PKG-ELE-001', '华东成套电气有限公司'),
    ('RFQ-UNERVEN-AUT-001-A', '待发送', null, '2026-06-03', '需先完成控制系统边界澄清。', 'PKG-AUT-001', '深圳自动化系统集成有限公司'),
    ('RFQ-UNERVEN-INS-001-A', '待发送', null, '2026-06-07', '待确认仪表量程和防爆要求后发送。', 'PKG-INS-001', '江苏仪表科技有限公司'),
    ('RFQ-UNERVEN-MEC-001-A', '待发送', null, '2026-06-10', '待确认介质、流量、扬程和材质。', 'PKG-MEC-001', '浙江泵阀制造有限公司'),
    ('RFQ-UNERVEN-BLD-001-A', '待发送', null, '2026-06-12', '待确认国标、材质等级和包装要求。', 'PKG-BLD-001', '河北工程辅材供应链有限公司')
) as v(inquiry_no, status, sent_date, quote_due_date, feedback, package_code, supplier_name)
join "epcSupplyPackages" p on p."packageCode" = v.package_code
join "epcSuppliers" s on s.name = v.supplier_name
where not exists (
  select 1 from "epcInquiries" i where i."inquiryNo" = v.inquiry_no
);

with project as (
  select id from "epcProjects" where code = 'UNERVEN-DEV-001' limit 1
)
insert into "epcClarifications" (
  "createdAt", "updatedAt", "projectId", "packageId", subject, question, response,
  type, status, "ownerId", "dueDate", "createdById", "updatedById"
)
select now(), now(), project.id, p.id, v.subject, v.question, null,
  v.type, v.status, v.owner_id, v.due_date::date, 1, 1
from project
cross join (
  values
    ('控制系统供货边界确认', 'PLC/SCADA 是否仅包含国内供货和资料，是否排除海外现场安装、调试、培训和通讯联调？', '技术澄清', '待提出', 2, '2026-05-31', 'PKG-AUT-001'),
    ('电气柜防护等级和电压制式确认', '请总包确认电气柜 IP 等级、额定电压、频率、接地制式及当地标准要求。', '技术澄清', '待提出', 2, '2026-05-31', 'PKG-ELE-001'),
    ('建材辅材标准和损耗率确认', '安装辅材按国标报价是否可接受，是否需要计入损耗率、备品或特殊包装？', '范围边界', '待提出', 2, '2026-06-02', 'PKG-BLD-001'),
    ('报价有效期和运输边界确认', '对总包报价是否按国内交付价，是否排除国际运输、目的港清关、海外安装和现场服务？', '商务澄清', '待提出', 3, '2026-06-02', null)
) as v(subject, question, type, status, owner_id, due_date, package_code)
left join "epcSupplyPackages" p on p."packageCode" = v.package_code
where not exists (
  select 1 from "epcClarifications" c where c.subject = v.subject
);
