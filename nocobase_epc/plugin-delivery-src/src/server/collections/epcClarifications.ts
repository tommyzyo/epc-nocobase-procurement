import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcClarifications',
  title: '总包澄清沟通',
  titleField: 'subject',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'project', target: 'epcProjects', foreignKey: 'projectId', interface: 'recordPicker', uiSchema: { title: '项目', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '关联供货包', 'x-component': 'RecordPicker' } },
    { type: 'string', name: 'subject', interface: 'input', uiSchema: { title: '问题标题', 'x-component': 'Input', required: true } },
    { type: 'text', name: 'question', interface: 'textarea', uiSchema: { title: '问题内容', 'x-component': 'Input.TextArea' } },
    { type: 'text', name: 'response', interface: 'textarea', uiSchema: { title: '答复/结论', 'x-component': 'Input.TextArea' } },
    { type: 'string', name: 'type', defaultValue: '技术澄清', interface: 'select', uiSchema: { title: '类型', 'x-component': 'Select', enum: [
      { label: '技术澄清', value: '技术澄清' },
      { label: '商务澄清', value: '商务澄清' },
      { label: '范围边界', value: '范围边界' },
      { label: '交付要求', value: '交付要求' },
      { label: '其他', value: '其他' },
    ] } },
    { type: 'string', name: 'status', defaultValue: '待提出', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待提出', value: '待提出' },
      { label: '已发总包', value: '已发总包' },
      { label: '等待答复', value: '等待答复' },
      { label: '已答复', value: '已答复' },
      { label: '已关闭', value: '已关闭' },
    ] } },
    { type: 'belongsTo', name: 'owner', target: 'users', foreignKey: 'ownerId', interface: 'recordPicker', uiSchema: { title: '责任人', 'x-component': 'RecordPicker' } },
    { type: 'dateOnly', name: 'dueDate', interface: 'date', uiSchema: { title: '截止日期', 'x-component': 'DatePicker' } },
  ],
});
