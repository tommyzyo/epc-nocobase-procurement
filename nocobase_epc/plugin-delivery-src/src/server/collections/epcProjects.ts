import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcProjects',
  title: 'EPC 项目',
  titleField: 'name',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'string', name: 'code', unique: true, interface: 'input', uiSchema: { title: '项目编号', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'name', interface: 'input', uiSchema: { title: '项目名称', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'contractor', interface: 'input', uiSchema: { title: '总包方', 'x-component': 'Input' } },
    { type: 'string', name: 'owner', interface: 'input', uiSchema: { title: '业主/最终用户', 'x-component': 'Input' } },
    { type: 'string', name: 'country', defaultValue: '委内瑞拉', interface: 'input', uiSchema: { title: '国家/地区', 'x-component': 'Input' } },
    { type: 'string', name: 'phase', defaultValue: '机会识别', interface: 'select', uiSchema: { title: '项目阶段', 'x-component': 'Select', enum: [
      { label: '机会识别', value: '机会识别' },
      { label: '澄清拆包', value: '澄清拆包' },
      { label: '询价报价', value: '询价报价' },
      { label: '总包跟进', value: '总包跟进' },
      { label: '国内交付', value: '国内交付' },
      { label: '暂停', value: '暂停' },
      { label: '关闭', value: '关闭' },
    ] } },
    { type: 'string', name: 'status', defaultValue: '进行中', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '进行中', value: '进行中' },
      { label: '风险', value: '风险' },
      { label: '暂停', value: '暂停' },
      { label: '完成', value: '完成' },
    ] } },
    { type: 'belongsTo', name: 'technicalOwner', target: 'users', foreignKey: 'technicalOwnerId', interface: 'recordPicker', uiSchema: { title: '技术支持负责人', 'x-component': 'RecordPicker' } },
    { type: 'belongsTo', name: 'commercialOwner', target: 'users', foreignKey: 'commercialOwnerId', interface: 'recordPicker', uiSchema: { title: '商务负责人', 'x-component': 'RecordPicker' } },
    { type: 'dateOnly', name: 'expectedQuoteDate', interface: 'date', uiSchema: { title: '预计报价日期', 'x-component': 'DatePicker' } },
    { type: 'text', name: 'description', interface: 'textarea', uiSchema: { title: '项目说明', 'x-component': 'Input.TextArea' } },
    { type: 'hasMany', name: 'supplyPackages', target: 'epcSupplyPackages', foreignKey: 'projectId' },
    { type: 'hasMany', name: 'tasks', target: 'epcTasks', foreignKey: 'projectId' },
  ],
});
