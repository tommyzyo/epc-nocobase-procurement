import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcInquiries',
  title: '询价记录',
  titleField: 'inquiryNo',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '供货包', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'supplier', target: 'epcSuppliers', foreignKey: 'supplierId', interface: 'recordPicker', uiSchema: { title: '供应商', 'x-component': 'RecordPicker', required: true } },
    { type: 'string', name: 'inquiryNo', unique: true, interface: 'input', uiSchema: { title: '询价编号', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'status', defaultValue: '待发送', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待发送', value: '待发送' },
      { label: '已发送', value: '已发送' },
      { label: '已回复', value: '已回复' },
      { label: '无响应', value: '无响应' },
      { label: '放弃', value: '放弃' },
    ] } },
    { type: 'belongsTo', name: 'follower', target: 'users', foreignKey: 'followerId', interface: 'recordPicker', uiSchema: { title: '跟单', 'x-component': 'RecordPicker' } },
    { type: 'dateOnly', name: 'sentDate', interface: 'date', uiSchema: { title: '发送日期', 'x-component': 'DatePicker' } },
    { type: 'dateOnly', name: 'quoteDueDate', interface: 'date', uiSchema: { title: '报价截止日', 'x-component': 'DatePicker' } },
    { type: 'text', name: 'supplierFeedback', interface: 'textarea', uiSchema: { title: '供应商反馈', 'x-component': 'Input.TextArea' } },
    { type: 'hasMany', name: 'quotes', target: 'epcQuotes', foreignKey: 'inquiryId' },
  ],
});
