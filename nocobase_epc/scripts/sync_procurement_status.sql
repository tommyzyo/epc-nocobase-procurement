begin;

with recommended_quotes_flagged as (
  update "epcQuotes"
  set
    "updatedAt" = now(),
    recommended = true
  where status = '推荐'
    and recommended is distinct from true
  returning id
)
select 'recommended_quotes_flagged' as metric, count(*) from recommended_quotes_flagged;

with replied_inquiries_from_quotes as (
  update "epcInquiries" i
  set
    "updatedAt" = now(),
    status = '已回复'
  where i.status in ('待发送', '已发送', '无响应')
    and exists (
      select 1
      from "epcQuotes" q
      where q."inquiryId" = i.id
    )
  returning i.id
)
select 'replied_inquiries_from_quotes' as metric, count(*) from replied_inquiries_from_quotes;

with package_stats as (
  select
    sp.id as package_id,
    count(i.id) as inquiry_count,
    count(i.id) filter (where i.status = '待发送') as pending_inquiry_count,
    count(i.id) filter (where i.status = '已发送') as sent_inquiry_count,
    count(i.id) filter (where i.status = '已回复') as replied_inquiry_count,
    count(q.id) as quote_count,
    count(q.id) filter (where q.recommended = true) as recommended_quote_count
  from "epcSupplyPackages" sp
  left join "epcInquiries" i on i."packageId" = sp.id
  left join "epcQuotes" q on q."inquiryId" = i.id
  group by sp.id
),
updated_packages as (
  update "epcSupplyPackages" sp
  set
    "updatedAt" = now(),
    status = case
      when ps.recommended_quote_count > 0 then '待报价汇总'
      when ps.quote_count > 0 then '待报价汇总'
      when ps.sent_inquiry_count > 0 or ps.replied_inquiry_count > 0 then '询价中'
      when ps.inquiry_count > 0 and sp.status = '待询价' then '待询价'
      else sp.status
    end
  from package_stats ps
  where ps.package_id = sp.id
    and sp.status is distinct from case
      when ps.recommended_quote_count > 0 then '待报价汇总'
      when ps.quote_count > 0 then '待报价汇总'
      when ps.sent_inquiry_count > 0 or ps.replied_inquiry_count > 0 then '询价中'
      when ps.inquiry_count > 0 and sp.status = '待询价' then '待询价'
      else sp.status
    end
  returning sp.id
)
select 'updated_packages' as metric, count(*) from updated_packages;

with package_task_stats as (
  select
    t.id as task_id,
    count(i.id) as inquiry_count,
    count(i.id) filter (where i.status = '已发送') as sent_inquiry_count,
    count(i.id) filter (where i.status = '已回复') as replied_inquiry_count,
    count(q.id) as quote_count
  from "epcTasks" t
  join "epcSupplyPackages" sp on sp.id = t."packageId"
  left join "epcInquiries" i on i."packageId" = sp.id
  left join "epcQuotes" q on q."inquiryId" = i.id
  group by t.id
),
updated_package_todos as (
  update "epcTodoItems" todo
  set
    "updatedAt" = now(),
    status = case
      when pts.quote_count > 0 and todo.status in ('待处理', '进行中') then '已提交'
      when (pts.sent_inquiry_count > 0 or pts.replied_inquiry_count > 0) and todo.status = '待处理' then '进行中'
      else todo.status
    end
  from package_task_stats pts
  where pts.task_id = todo."taskId"
    and todo.status not in ('已验收', '取消')
    and todo.status is distinct from case
      when pts.quote_count > 0 and todo.status in ('待处理', '进行中') then '已提交'
      when (pts.sent_inquiry_count > 0 or pts.replied_inquiry_count > 0) and todo.status = '待处理' then '进行中'
      else todo.status
    end
  returning todo.id
)
select 'updated_package_todos' as metric, count(*) from updated_package_todos;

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
updated_task_rollup as (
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
select 'tasks_rollup_updated' as metric, count(*) from updated_task_rollup;

commit;
