import { defineCollection } from '@nocobase/database';

export default defineCollection({
  name: 'epcBomItems',
  title: 'EPC BOM 明细',
  titleField: 'itemName',
  createdBy: true,
  updatedBy: true,
  logging: true,
  shared: true,
  fields: [
    { type: 'belongsTo', name: 'project', target: 'epcProjects', foreignKey: 'projectId', interface: 'recordPicker', uiSchema: { title: '项目', 'x-component': 'RecordPicker', required: true } },
    { type: 'string', name: 'sourceRowId', interface: 'input', uiSchema: { title: '来源行号', 'x-component': 'Input' } },
    { type: 'string', name: 'itemCode', interface: 'input', uiSchema: { title: '物料/设备编码', 'x-component': 'Input' } },
    { type: 'string', name: 'itemName', interface: 'input', uiSchema: { title: '名称', 'x-component': 'Input', required: true } },
    { type: 'text', name: 'specification', interface: 'textarea', uiSchema: { title: '规格参数', 'x-component': 'Input.TextArea' } },
    { type: 'decimal', name: 'quantity', precision: 18, scale: 4, interface: 'number', uiSchema: { title: '数量', 'x-component': 'InputNumber' } },
    { type: 'string', name: 'unit', interface: 'input', uiSchema: { title: '单位', 'x-component': 'Input' } },
    { type: 'string', name: 'discipline', interface: 'input', uiSchema: { title: '专业', 'x-component': 'Input' } },
    { type: 'string', name: 'systemName', interface: 'input', uiSchema: { title: '系统/区域', 'x-component': 'Input' } },
    { type: 'string', name: 'drawingNo', interface: 'input', uiSchema: { title: '来源图纸', 'x-component': 'Input' } },
    { type: 'string', name: 'supplyAvailability', defaultValue: '待判断', interface: 'select', uiSchema: { title: '可供性', 'x-component': 'Select', enum: [
      { label: '可供', value: '可供' },
      { label: '待判断', value: '待判断' },
      { label: '需澄清', value: '需澄清' },
      { label: '暂不供', value: '暂不供' },
    ] } },
    { type: 'string', name: 'status', defaultValue: '待拆包', interface: 'select', uiSchema: { title: '状态', 'x-component': 'Select', enum: [
      { label: '待拆包', value: '待拆包' },
      { label: '已拆包', value: '已拆包' },
      { label: '已询价', value: '已询价' },
      { label: '已报价', value: '已报价' },
      { label: '搁置', value: '搁置' },
    ] } },
    { type: 'jsonb', name: 'rawData', interface: 'json', uiSchema: { title: '原始数据', 'x-component': 'Json' } },
    { type: 'text', name: 'notes', interface: 'textarea', uiSchema: { title: '备注', 'x-component': 'Input.TextArea' } },
  ],
});
