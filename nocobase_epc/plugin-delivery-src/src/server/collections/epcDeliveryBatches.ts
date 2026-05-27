import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcDeliveryBatches',
  title: '国内交付批次',
  titleField: 'batchNo',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'project', target: 'epcProjects', foreignKey: 'projectId', interface: 'recordPicker', uiSchema: { title: '项目', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '供货包', 'x-component': 'RecordPicker' } },
    { type: 'string', name: 'batchNo', unique: true, interface: 'input', uiSchema: { title: '批次号', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'status', defaultValue: '计划中', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '计划中', value: '计划中' },
      { label: '备货中', value: '备货中' },
      { label: '已发货', value: '已发货' },
      { label: '已签收', value: '已签收' },
      { label: '异常', value: '异常' },
    ] } },
    { type: 'dateOnly', name: 'plannedDate', interface: 'date', uiSchema: { title: '计划日期', 'x-component': 'DatePicker' } },
    { type: 'dateOnly', name: 'actualDate', interface: 'date', uiSchema: { title: '实际日期', 'x-component': 'DatePicker' } },
    { type: 'string', name: 'logisticsProvider', interface: 'input', uiSchema: { title: '物流/承运方', 'x-component': 'Input' } },
    { type: 'string', name: 'trackingNo', interface: 'input', uiSchema: { title: '物流单号', 'x-component': 'Input' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '备注', 'x-component': 'Input.TextArea' } },
  ],
});
