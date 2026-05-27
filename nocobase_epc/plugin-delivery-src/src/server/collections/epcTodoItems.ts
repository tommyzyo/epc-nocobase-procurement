import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcTodoItems',
  title: '个人待办清单',
  titleField: 'title',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'task', target: 'epcTasks', foreignKey: 'taskId', interface: 'recordPicker', uiSchema: { title: '主任务', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'assignee', target: 'users', foreignKey: 'assigneeId', interface: 'recordPicker', uiSchema: { title: '执行人', 'x-component': 'RecordPicker', required: true } },
    { type: 'string', name: 'title', interface: 'input', uiSchema: { title: '待办事项', 'x-component': 'Input', required: true } },
    { type: 'text', name: 'instruction', interface: 'textarea', uiSchema: { title: '执行说明', 'x-component': 'Input.TextArea' } },
    { type: 'string', name: 'status', defaultValue: '待处理', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待处理', value: '待处理' },
      { label: '进行中', value: '进行中' },
      { label: '已提交', value: '已提交' },
      { label: '已验收', value: '已验收' },
      { label: '退回', value: '退回' },
    ] } },
    { type: 'dateOnly', name: 'dueDate', interface: 'date', uiSchema: { title: '截止日期', 'x-component': 'DatePicker' } },
    { type: 'date', name: 'completedAt', interface: 'datetime', uiSchema: { title: '完成时间', 'x-component': 'DatePicker' } },
    { type: 'jsonb', name: 'externalInputs', interface: 'json', uiSchema: { title: '外部信息录入', 'x-component': 'Json' } },
  ],
});
