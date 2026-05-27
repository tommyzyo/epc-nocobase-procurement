begin;

with users_map as (
  select
    (select id from users where username = 'tech_support' limit 1) as tech_id,
    (select id from users where username = 'commercial' limit 1) as commercial_id,
    (select id from users where username = 'expeditor' limit 1) as expeditor_id
),
package_tasks as (
  select
    sp.id as package_id,
    sp."projectId" as project_id,
    sp."packageName" as package_name,
    sp."packageCode" as package_code,
    sp.status as package_status,
    sp.priority as package_priority,
    case
      when sp.status = '待拆包确认' then '总包澄清'
      else '询价'
    end as task_type,
    case
      when sp.status = '待拆包确认' then '[澄清] ' || sp."packageName" || ' - 供货边界与总包澄清'
      else '[询价] ' || sp."packageName" || ' - 供应商询价与报价收集'
    end as task_title,
    case
      when sp.priority = '高' then '高'
      when sp.priority = '低' then '普通'
      else sp.priority
    end as task_priority,
    case
      when sp.status = '待拆包确认' then (select tech_id from users_map)
      else (select expeditor_id from users_map)
    end as assignee_id
  from "epcSupplyPackages" sp
  where sp."packageCode" like 'OPP-PKG-%'
),
inserted_tasks as (
  insert into "epcTasks"
    ("createdAt", "updatedAt", "projectId", "packageId", "taskType", title, description, status, priority, "assigneeId", "createdById", "updatedById")
  select
    now(),
    now(),
    pt.project_id,
    pt.package_id,
    pt.task_type,
    pt.task_title,
    '由机会表导入后自动生成的供货包跟进任务。供货包编码：' || pt.package_code || '；当前状态：' || pt.package_status || '；优先级：' || pt.package_priority,
    '待处理',
    pt.task_priority,
    pt.assignee_id,
    (select tech_id from users_map),
    (select tech_id from users_map)
  from package_tasks pt
  where not exists (
    select 1 from "epcTasks" t
    where t."packageId" = pt.package_id
      and t.title = pt.task_title
  )
  returning id
)
select 'created_package_tasks' as metric, count(*) from inserted_tasks;

with users_map as (
  select
    (select id from users where username = 'tech_support' limit 1) as tech_id,
    (select id from users where username = 'commercial' limit 1) as commercial_id,
    (select id from users where username = 'expeditor' limit 1) as expeditor_id
),
task_rows as (
  select
    t.id as task_id,
    t.title as task_title,
    sp."packageName" as package_name,
    sp.status as package_status
  from "epcTasks" t
  join "epcSupplyPackages" sp on sp.id = t."packageId"
  where sp."packageCode" like 'OPP-PKG-%'
    and (
      t.title = '[询价] ' || sp."packageName" || ' - 供应商询价与报价收集'
      or t.title = '[澄清] ' || sp."packageName" || ' - 供货边界与总包澄清'
    )
),
todo_source as (
  select
    tr.task_id,
    case when tr.package_status = '待拆包确认' then (select tech_id from users_map) else (select expeditor_id from users_map) end as assignee_id,
    case when tr.package_status = '待拆包确认' then '确认' || tr.package_name || '是否纳入主动报价范围' else '整理' || tr.package_name || '询价清单' end as title,
    case when tr.package_status = '待拆包确认' then '结合 BOM 明细、供货难度和责任边界，判断该包是否进入第一轮报价，或仅作为待澄清/备选范围。' else '按名称、规格、单位、数量、专业、风险提示整理成可发给供应商的询价清单。' end as instruction
  from task_rows tr
  union all
  select
    tr.task_id,
    case when tr.package_status = '待拆包确认' then (select commercial_id from users_map) else (select expeditor_id from users_map) end as assignee_id,
    case when tr.package_status = '待拆包确认' then '向总包提出' || tr.package_name || '供货边界澄清' else '联系2-3家供应商并录入' || tr.package_name || '反馈' end as title,
    case when tr.package_status = '待拆包确认' then '把品牌、标准、接口、调试、验收、报价口径等问题整理成对总包沟通项。' else '至少联系2-3家供应商，录入报价意向、交期、资质、样本、偏差和需澄清问题。' end as instruction
  from task_rows tr
),
inserted_todos as (
  insert into "epcTodoItems"
    ("createdAt", "updatedAt", "taskId", "assigneeId", title, instruction, status, "createdById", "updatedById")
  select
    now(),
    now(),
    ts.task_id,
    ts.assignee_id,
    ts.title,
    ts.instruction,
    '待处理',
    (select tech_id from users_map),
    (select tech_id from users_map)
  from todo_source ts
  where not exists (
    select 1 from "epcTodoItems" todo
    where todo."taskId" = ts.task_id
      and todo.title = ts.title
  )
  returning id
)
select 'created_package_todos' as metric, count(*) from inserted_todos;

commit;
