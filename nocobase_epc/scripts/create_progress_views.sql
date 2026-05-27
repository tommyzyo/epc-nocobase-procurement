create or replace view epc_v_package_progress as
select
  sp.id as package_id,
  sp."packageCode" as package_code,
  sp."packageName" as package_name,
  sp.discipline,
  sp.priority,
  sp.status as package_status,
  sp."bomItemCount" as bom_item_count,
  count(distinct i.id) as inquiry_count,
  count(distinct i.id) filter (where i.status = '待发送') as pending_inquiry_count,
  count(distinct i.id) filter (where i.status = '已发送') as sent_inquiry_count,
  count(distinct i.id) filter (where i.status = '已回复') as replied_inquiry_count,
  count(distinct q.id) as quote_count,
  count(distinct q.id) filter (where q.recommended = true) as recommended_quote_count,
  count(distinct t.id) as task_count,
  count(distinct todo.id) as todo_count,
  count(distinct todo.id) filter (where todo.status in ('已提交', '已验收')) as submitted_todo_count,
  case
    when count(distinct q.id) filter (where q.recommended = true) > 0 then '已有推荐报价'
    when count(distinct q.id) > 0 then '待评审报价'
    when count(distinct i.id) filter (where i.status in ('已发送', '已回复')) > 0 then '询价跟进中'
    when count(distinct i.id) > 0 then '询价待发送'
    when sp.status = '待拆包确认' then '待澄清拆包'
    else '待启动'
  end as progress_stage
from "epcSupplyPackages" sp
left join "epcInquiries" i on i."packageId" = sp.id
left join "epcQuotes" q on q."inquiryId" = i.id
left join "epcTasks" t on t."packageId" = sp.id
left join "epcTodoItems" todo on todo."taskId" = t.id
where sp."packageCode" like 'OPP-PKG-%'
group by sp.id, sp."packageCode", sp."packageName", sp.discipline, sp.priority, sp.status, sp."bomItemCount";

create or replace view epc_v_user_workload as
select
  u.id as user_id,
  u.username,
  u.nickname,
  count(todo.id) as todo_count,
  count(todo.id) filter (where todo.status = '待处理') as pending_todo_count,
  count(todo.id) filter (where todo.status = '进行中') as in_progress_todo_count,
  count(todo.id) filter (where todo.status = '已提交') as submitted_todo_count,
  count(todo.id) filter (where todo.status = '已验收') as accepted_todo_count,
  count(distinct t.id) as task_count,
  count(distinct t.id) filter (where t.status = '待处理') as pending_task_count,
  count(distinct t.id) filter (where t.status = '进行中') as in_progress_task_count,
  count(distinct t.id) filter (where t.status = '待审核') as review_task_count
from users u
left join "epcTodoItems" todo on todo."assigneeId" = u.id
left join "epcTasks" t on t.id = todo."taskId"
where u.username in ('tech_support', 'commercial', 'expeditor')
group by u.id, u.username, u.nickname;

create or replace view epc_v_project_dashboard as
select
  p.id as project_id,
  p.code as project_code,
  p.name as project_name,
  count(distinct sp.id) as package_count,
  count(distinct b.id) as bom_item_count,
  count(distinct i.id) as inquiry_count,
  count(distinct i.id) filter (where i.status = '待发送') as pending_inquiry_count,
  count(distinct i.id) filter (where i.status = '已发送') as sent_inquiry_count,
  count(distinct q.id) as quote_count,
  count(distinct t.id) as task_count,
  count(distinct t.id) filter (where t.status = '待处理') as pending_task_count,
  count(distinct t.id) filter (where t.status = '进行中') as in_progress_task_count,
  count(distinct t.id) filter (where t.status = '待审核') as review_task_count,
  count(distinct todo.id) as todo_count,
  count(distinct todo.id) filter (where todo.status = '待处理') as pending_todo_count
from "epcProjects" p
left join "epcSupplyPackages" sp on sp."projectId" = p.id
left join "epcBomItems" b on b."projectId" = p.id
left join "epcInquiries" i on i."packageId" = sp.id
left join "epcQuotes" q on q."inquiryId" = i.id
left join "epcTasks" t on t."projectId" = p.id
left join "epcTodoItems" todo on todo."taskId" = t.id
where p.code = 'UNERVEN-DEV-001'
group by p.id, p.code, p.name;

create or replace view epc_v_task_completion as
select
  p.id as project_id,
  p.code as project_code,
  p.name as project_name,
  count(distinct t.id) as task_count,
  count(distinct t.id) filter (where t.status = '待处理') as pending_task_count,
  count(distinct t.id) filter (where t.status = '进行中') as in_progress_task_count,
  count(distinct t.id) filter (where t.status = '待审核') as review_task_count,
  count(distinct t.id) filter (where t.status = '已完成') as completed_task_count,
  count(distinct t.id) filter (
    where t."dueDate" is not null
      and t."dueDate" < current_date
      and t.status not in ('已完成', '取消')
  ) as overdue_task_count,
  count(distinct todo.id) as todo_count,
  count(distinct todo.id) filter (where todo.status = '待处理') as pending_todo_count,
  count(distinct todo.id) filter (where todo.status = '进行中') as in_progress_todo_count,
  count(distinct todo.id) filter (where todo.status = '已提交') as submitted_todo_count,
  count(distinct todo.id) filter (where todo.status = '已验收') as accepted_todo_count,
  count(distinct todo.id) filter (
    where todo."dueDate" is not null
      and todo."dueDate" < current_date
      and todo.status not in ('已提交', '已验收', '取消')
  ) as overdue_todo_count,
  case
    when count(distinct t.id) = 0 then 0
    else round(
      count(distinct t.id) filter (where t.status = '已完成')::numeric
      * 100 / count(distinct t.id),
      2
    )
  end as task_completion_rate,
  case
    when count(distinct todo.id) = 0 then 0
    else round(
      count(distinct todo.id) filter (where todo.status in ('已提交', '已验收'))::numeric
      * 100 / count(distinct todo.id),
      2
    )
  end as todo_submission_rate,
  case
    when count(distinct t.id) filter (
      where t."dueDate" is not null
        and t."dueDate" < current_date
        and t.status not in ('已完成', '取消')
    ) > 0
      or count(distinct todo.id) filter (
        where todo."dueDate" is not null
          and todo."dueDate" < current_date
          and todo.status not in ('已提交', '已验收', '取消')
      ) > 0 then '存在逾期'
    when count(distinct t.id) > 0
      and count(distinct t.id) = count(distinct t.id) filter (where t.status = '已完成') then '全部完成'
    when count(distinct todo.id) filter (where todo.status = '已提交') > 0 then '待验收'
    when count(distinct t.id) filter (where t.status = '进行中') > 0
      or count(distinct todo.id) filter (where todo.status = '进行中') > 0 then '推进中'
    else '待启动'
  end as progress_stage
from "epcProjects" p
left join "epcTasks" t on t."projectId" = p.id
left join "epcTodoItems" todo on todo."taskId" = t.id
where p.code = 'UNERVEN-DEV-001'
group by p.id, p.code, p.name;
