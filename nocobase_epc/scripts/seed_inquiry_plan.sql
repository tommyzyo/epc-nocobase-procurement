begin;

with category_seed(category, package_name, supplier_name, region) as (
  values
    ('管材管件', '管材管件包', '待寻源-管材管件供应商A', '待定'),
    ('管材管件', '管材管件包', '待寻源-管材管件供应商B', '待定'),
    ('阀门', '阀门包', '待寻源-阀门供应商A', '待定'),
    ('阀门', '阀门包', '待寻源-阀门供应商B', '待定'),
    ('暖通风管辅材', '暖通风管辅材包', '待寻源-暖通风管辅材供应商A', '待定'),
    ('暖通风管辅材', '暖通风管辅材包', '待寻源-暖通风管辅材供应商B', '待定'),
    ('电线电缆', '电线电缆包', '待寻源-电线电缆供应商A', '待定'),
    ('电线电缆', '电线电缆包', '待寻源-电线电缆供应商B', '待定'),
    ('箱柜成套', '箱柜成套包', '待寻源-箱柜成套供应商A', '待定'),
    ('箱柜成套', '箱柜成套包', '待寻源-箱柜成套供应商B', '待定'),
    ('电气通信辅材', '电气通信辅材包', '待寻源-电气通信辅材供应商A', '待定'),
    ('电气通信辅材', '电气通信辅材包', '待寻源-电气通信辅材供应商B', '待定'),
    ('保温材料', '保温材料包', '待寻源-保温材料供应商A', '待定'),
    ('保温材料', '保温材料包', '待寻源-保温材料供应商B', '待定'),
    ('弱电智能化', '弱电智能化设备包', '待寻源-弱电智能化供应商A', '待定'),
    ('弱电智能化', '弱电智能化设备包', '待寻源-弱电智能化供应商B', '待定'),
    ('照明灯具', '照明灯具包', '待寻源-照明灯具供应商A', '待定'),
    ('照明灯具', '照明灯具包', '待寻源-照明灯具供应商B', '待定'),
    ('自控仪表', '自控仪表包', '待寻源-自控仪表供应商A', '待定'),
    ('自控仪表', '自控仪表包', '待寻源-自控仪表供应商B', '待定'),
    ('安装辅材', '安装辅材包', '待寻源-安装辅材供应商A', '待定'),
    ('安装辅材', '安装辅材包', '待寻源-安装辅材供应商B', '待定')
),
inserted_suppliers as (
  insert into "epcSuppliers"
    ("createdAt", "updatedAt", name, category, region, rating, notes, "createdById", "updatedById")
  select
    now(),
    now(),
    supplier_name,
    category,
    region,
    0,
    '系统占位供应商，用于生成第一轮询价计划；跟单确认真实供应商后可替换名称、联系人和联系方式。',
    (select id from users where username = 'tech_support' limit 1),
    (select id from users where username = 'tech_support' limit 1)
  from category_seed cs
  where not exists (select 1 from "epcSuppliers" s where s.name = cs.supplier_name)
  returning id
)
select 'created_placeholder_suppliers' as metric, count(*) from inserted_suppliers;

with package_supplier_plan as (
  select
    sp.id as package_id,
    sp."packageCode" as package_code,
    sp."packageName" as package_name,
    s.id as supplier_id,
    row_number() over (partition by sp.id order by s.name) as supplier_seq
  from "epcSupplyPackages" sp
  join "epcSuppliers" s
    on (
      (sp."packageName" = '管材管件包' and s.name like '待寻源-管材管件供应商%')
      or (sp."packageName" = '阀门包' and s.name like '待寻源-阀门供应商%')
      or (sp."packageName" = '暖通风管辅材包' and s.name like '待寻源-暖通风管辅材供应商%')
      or (sp."packageName" = '电线电缆包' and s.name like '待寻源-电线电缆供应商%')
      or (sp."packageName" = '箱柜成套包' and s.name like '待寻源-箱柜成套供应商%')
      or (sp."packageName" = '电气通信辅材包' and s.name like '待寻源-电气通信辅材供应商%')
      or (sp."packageName" = '保温材料包' and s.name like '待寻源-保温材料供应商%')
      or (sp."packageName" = '弱电智能化设备包' and s.name like '待寻源-弱电智能化供应商%')
      or (sp."packageName" = '照明灯具包' and s.name like '待寻源-照明灯具供应商%')
      or (sp."packageName" = '自控仪表包' and s.name like '待寻源-自控仪表供应商%')
      or (sp."packageName" = '安装辅材包' and s.name like '待寻源-安装辅材供应商%')
    )
  where sp."packageCode" like 'OPP-PKG-%'
    and sp.status in ('待询价', '询价中')
),
inserted_inquiries as (
  insert into "epcInquiries"
    ("createdAt", "updatedAt", "packageId", "supplierId", "inquiryNo", status, "followerId", "quoteDueDate", "supplierFeedback", "createdById", "updatedById")
  select
    now(),
    now(),
    psp.package_id,
    psp.supplier_id,
    'INQ-' || psp.package_code || '-S' || lpad(psp.supplier_seq::text, 2, '0'),
    '待发送',
    (select id from users where username = 'expeditor' limit 1),
    current_date + interval '7 days',
    '系统根据机会供货包生成的第一轮询价计划；待跟单确认真实供应商联系方式后发送。',
    (select id from users where username = 'tech_support' limit 1),
    (select id from users where username = 'tech_support' limit 1)
  from package_supplier_plan psp
  where not exists (
    select 1 from "epcInquiries" i
    where i."inquiryNo" = 'INQ-' || psp.package_code || '-S' || lpad(psp.supplier_seq::text, 2, '0')
  )
  returning id
)
select 'created_planned_inquiries' as metric, count(*) from inserted_inquiries;

commit;
