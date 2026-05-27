import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcPackageItems',
  title: '供货包 BOM 关联',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'supplyPackage', target: 'epcSupplyPackages', foreignKey: 'packageId', interface: 'recordPicker', uiSchema: { title: '供货包', 'x-component': 'RecordPicker', required: true } },
    { type: 'belongsTo', name: 'bomItem', target: 'epcBomItems', foreignKey: 'bomItemId', interface: 'recordPicker', uiSchema: { title: 'BOM 明细', 'x-component': 'RecordPicker', required: true } },
    { type: 'decimal', name: 'quantity', precision: 18, scale: 4, interface: 'number', uiSchema: { title: '本包数量', 'x-component': 'InputNumber' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '备注', 'x-component': 'Input.TextArea' } },
  ],
});
