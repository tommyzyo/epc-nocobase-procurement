begin;

insert into collections (key, name, title, inherit, hidden, options, description, sort)
values (
  substr(md5('epcTaskCompletion'), 1, 11),
  'epcTaskCompletion',
  'EPC任务完成度看板',
  false,
  false,
  '{"template":"view","view":true,"schema":"public","viewName":"epc_v_task_completion","filterTargetKey":"project_id"}'::json,
  null,
  extract(epoch from now())::bigint
)
on conflict (name) do update
set title = excluded.title,
    options = excluded.options;

delete from fields where "collectionName" = 'epcTaskCompletion';

insert into fields (key, name, type, interface, description, "collectionName", "parentKey", "reverseKey", options, sort)
values
  (substr(md5('epcTaskCompletion.project_id'), 1, 11), 'project_id', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"项目ID","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 1),
  (substr(md5('epcTaskCompletion.project_code'), 1, 11), 'project_code', 'string', 'input', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"string","title":"项目编号","x-component":"Input"}}'::json, 2),
  (substr(md5('epcTaskCompletion.project_name'), 1, 11), 'project_name', 'string', 'input', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"string","title":"项目名称","x-component":"Input"}}'::json, 3),
  (substr(md5('epcTaskCompletion.task_count'), 1, 11), 'task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"主任务数","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 4),
  (substr(md5('epcTaskCompletion.pending_task_count'), 1, 11), 'pending_task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"待处理任务","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 5),
  (substr(md5('epcTaskCompletion.in_progress_task_count'), 1, 11), 'in_progress_task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"进行中任务","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 6),
  (substr(md5('epcTaskCompletion.review_task_count'), 1, 11), 'review_task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"待审核任务","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 7),
  (substr(md5('epcTaskCompletion.completed_task_count'), 1, 11), 'completed_task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"已完成任务","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 8),
  (substr(md5('epcTaskCompletion.overdue_task_count'), 1, 11), 'overdue_task_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"逾期任务","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 9),
  (substr(md5('epcTaskCompletion.todo_count'), 1, 11), 'todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"待办数","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 10),
  (substr(md5('epcTaskCompletion.pending_todo_count'), 1, 11), 'pending_todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"待处理待办","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 11),
  (substr(md5('epcTaskCompletion.in_progress_todo_count'), 1, 11), 'in_progress_todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"进行中待办","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 12),
  (substr(md5('epcTaskCompletion.submitted_todo_count'), 1, 11), 'submitted_todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"已提交待办","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 13),
  (substr(md5('epcTaskCompletion.accepted_todo_count'), 1, 11), 'accepted_todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"已验收待办","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 14),
  (substr(md5('epcTaskCompletion.overdue_todo_count'), 1, 11), 'overdue_todo_count', 'bigInt', 'integer', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"逾期待办","x-component":"InputNumber","x-component-props":{"stringMode":true,"step":"1"},"x-validator":"integer"}}'::json, 15),
  (substr(md5('epcTaskCompletion.task_completion_rate'), 1, 11), 'task_completion_rate', 'decimal', 'number', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"主任务完成率","x-component":"InputNumber","x-component-props":{"precision":2}}}'::json, 16),
  (substr(md5('epcTaskCompletion.todo_submission_rate'), 1, 11), 'todo_submission_rate', 'decimal', 'number', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"number","title":"待办提交率","x-component":"InputNumber","x-component-props":{"precision":2}}}'::json, 17),
  (substr(md5('epcTaskCompletion.progress_stage'), 1, 11), 'progress_stage', 'string', 'input', null, 'epcTaskCompletion', null, null, '{"uiSchema":{"type":"string","title":"进度阶段","x-component":"Input"}}'::json, 18);

commit;
