import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcDocuments',
  title: 'EPC 文件资料',
  titleField: 'title',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'project', target: 'epcProjects', foreignKey: 'projectId', interface: 'recordPicker', uiSchema: { title: '项目', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '供货包', 'x-component': 'RecordPicker' } },
    { type: 'string', name: 'title', interface: 'input', uiSchema: { title: '文件标题', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'docType', defaultValue: 'BOM', interface: 'select', uiSchema: { title: '文件类型', 'x-component': 'Select', enum: [
      { label: 'BOM', value: 'BOM' },
      { label: '图纸', value: '图纸' },
      { label: '澄清', value: '澄清' },
      { label: '询价', value: '询价' },
      { label: '报价', value: '报价' },
      { label: '合同/订单', value: '合同/订单' },
      { label: '交付资料', value: '交付资料' },
    ] } },
    { type: 'string', name: 'version', interface: 'input', uiSchema: { title: '版本', 'x-component': 'Input' } },
    { type: 'jsonb', name: 'fileRefs', interface: 'json', uiSchema: { title: '文件引用', 'x-component': 'Json' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '说明', 'x-component': 'Input.TextArea' } },
  ],
});
