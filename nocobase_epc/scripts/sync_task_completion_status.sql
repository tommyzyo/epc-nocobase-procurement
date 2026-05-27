begin;

with started_todos as (
  update "epcTodoItems"
  set
    "updatedAt" = now(),
    status = '进行中'
  where status = '待处理'
    and (
      nullif(trim(coalesce("externalSummary", '')), '') is not null
      or nullif(trim(coalesce("externalOrganization", '')), '') is not null
      or nullif(trim(coalesce("externalContact", '')), '') is not null
      or nullif(trim(coalesce("externalDeliveryNote", '')), '') is not null
      or "externalQuotedAmount" is not null
      or "nextFollowUpAt" is not null
    )
  returning id
)
select 'started_todos_from_external_input' as metric, count(*) from started_todos;

with completed_todos as (
  update "epcTodoItems"
  set
    "updatedAt" = now(),
    "completedAt" = coalesce("completedAt", now())
  where status in ('已提交', '已验收')
    and "completedAt" is null
  returning id
)
select 'completed_todos_stamped' as metric, count(*) from completed_todos;

with task_rollup as (
  select
    t.id as task_id,
    count(todo.id) as todo_count,
    count(todo.id) filter (where todo.status = '待处理') as pending_count,
    count(todo.id) filter (where todo.status = '进行中') as in_progress_count,
    count(todo.id) filter (where todo.status = '已提交') as submitted_count,
    count(todo.id) filter (where todo.status = '已验收') as accepted_count,
    count(todo.id) filter (where todo.status = '阻塞') as blocked_count,
    count(todo.id) filter (where todo.status in ('已提交', '已验收')) as submitted_or_accepted_count
  from "epcTasks" t
  join "epcTodoItems" todo on todo."taskId" = t.id
  group by t.id
),
task_next_status as (
  select
    task_id,
    case
      when todo_count > 0 and accepted_count = todo_count then '已完成'
      when todo_count > 0 and submitted_or_accepted_count = todo_count then '待审核'
      when blocked_count > 0 then '阻塞'
      when in_progress_count > 0 or submitted_or_accepted_count > 0 then '进行中'
      else '待处理'
    end as next_status
  from task_rollup
),
updated_tasks as (
  update "epcTasks" t
  set
    "updatedAt" = now(),
    status = nts.next_status,
    "completedAt" = case
      when nts.next_status = '已完成' then coalesce(t."completedAt", now())
      else null
    end
  from task_next_status nts
  where nts.task_id = t.id
    and t.status not in ('取消')
    and (
      t.status is distinct from nts.next_status
      or (nts.next_status = '已完成' and t."completedAt" is null)
      or (nts.next_status <> '已完成' and t."completedAt" is not null)
    )
  returning t.id
)
select 'tasks_rollup_updated' as metric, count(*) from updated_tasks;

commit;
