import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcSuppliers',
  title: '供应商库',
  titleField: 'name',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'string', name: 'name', interface: 'input', uiSchema: { title: '供应商名称', 'x-component': 'Input', required: true } },
    { type: 'string', name: 'category', interface: 'input', uiSchema: { title: '主要品类', 'x-component': 'Input' } },
    { type: 'string', name: 'contactName', interface: 'input', uiSchema: { title: '联系人', 'x-component': 'Input' } },
    { type: 'string', name: 'phone', interface: 'input', uiSchema: { title: '电话', 'x-component': 'Input' } },
    { type: 'string', name: 'email', interface: 'email', uiSchema: { title: '邮箱', 'x-component': 'Input' } },
    { type: 'string', name: 'region', interface: 'input', uiSchema: { title: '区域', 'x-component': 'Input' } },
    { type: 'integer', name: 'rating', interface: 'integer', uiSchema: { title: '评价分', 'x-component': 'InputNumber' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '备注', 'x-component': 'Input.TextArea' } },
  ],
});
