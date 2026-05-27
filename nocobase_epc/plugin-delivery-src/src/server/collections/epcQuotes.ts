import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcQuotes',
  title: '供应商报价',
  titleField: 'quoteNo',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'inquiry', target: 'epcInquiries', foreignKey: 'inquiryId', interface: 'recordPicker', uiSchema: { title: '询价', 'x-component': 'RecordPicker', required: true } },
    { type: 'string', name: 'quoteNo', interface: 'input', uiSchema: { title: '报价编号', 'x-component': 'Input', required: true } },
    { type: 'decimal', name: 'amount', precision: 18, scale: 2, interface: 'number', uiSchema: { title: '报价金额', 'x-component': 'InputNumber' } },
    { type: 'string', name: 'currency', defaultValue: 'CNY', interface: 'input', uiSchema: { title: '币种', 'x-component': 'Input' } },
    { type: 'integer', name: 'deliveryDays', interface: 'integer', uiSchema: { title: '交期天数', 'x-component': 'InputNumber' } },
    { type: 'dateOnly', name: 'validUntil', interface: 'date', uiSchema: { title: '有效期至', 'x-component': 'DatePicker' } },
    { type: 'boolean', name: 'recommended', defaultValue: false, interface: 'checkbox', uiSchema: { title: '推荐采用', 'x-component': 'Checkbox' } },
    { type: 'string', name: 'status', defaultValue: '待评审', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待评审', value: '待评审' },
      { label: '推荐', value: '推荐' },
      { label: '备选', value: '备选' },
      { label: '淘汰', value: '淘汰' },
    ] } },
    { type: 'text', name: 'terms', interface: 'textarea', uiSchema: { title: '商务条款', 'x-component': 'Input.TextArea' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '评审备注', 'x-component': 'Input.TextArea' } },
  ],
});
