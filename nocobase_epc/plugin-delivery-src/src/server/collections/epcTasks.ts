import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcTasks',
  title: 'EPC 主任务台',
  titleField: 'title',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'project', target: 'epcProjects', foreignKey: 'projectId', interface: 'recordPicker', uiSchema: { title: '项目', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '供货包', 'x-component': 'RecordPicker' } },
    { type: 'string', name: 'taskType', defaultValue: '询价', interface: 'select', uiSchema: { title: '任务类型', 'x-component': 'Select', enum: [
      { label: '总包澄清', value: '总包澄清' },
      { label: '拆包', value: '拆包' },
      { label: '询价', value: '询价' },
      { label: '报价汇总', value: '报价汇总' },
      { label: '商务跟进', value: '商务跟进' },
      { label: '交付批次', value: '交付批次' },
    ] } },
    { type: 'string', name: 'title', interface: 'input', uiSchema: { title: '任务标题', 'x-component': 'Input', required: true } },
    { type: 'text', name: 'description', interface: 'textarea', uiSchema: { title: '任务说明', 'x-component': 'Input.TextArea' } },
    { type: 'string', name: 'status', defaultValue: '待处理', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待处理', value: '待处理' },
      { label: '进行中', value: '进行中' },
      { label: '待审核', value: '待审核' },
      { label: '已完成', value: '已完成' },
      { label: '阻塞', value: '阻塞' },
      { label: '取消', value: '取消' },
    ] } },
    { type: 'string', name: 'priority', defaultValue: '普通', interface: 'select', uiSchema: { title: '优先级', 'x-component': 'Select', enum: [
      { label: '紧急', value: '紧急' },
      { label: '高', value: '高' },
      { label: '普通', value: '普通' },
      { label: '低', value: '低' },
    ] } },
    { type: 'belongsTo', name: 'assignee', target: 'users', foreignKey: 'assigneeId', interface: 'recordPicker', uiSchema: { title: '负责人', 'x-component': 'RecordPicker' } },
    { type: 'dateOnly', name: 'dueDate', interface: 'date', uiSchema: { title: '截止日期', 'x-component': 'DatePicker' } },
    { type: 'date', name: 'completedAt', interface: 'datetime', uiSchema: { title: '完成时间', 'x-component': 'DatePicker' } },
    { type: 'hasMany', name: 'todos', target: 'epcTodoItems', foreignKey: 'taskId' },
  ],
});
