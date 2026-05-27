#!/usr/bin/env node
const { execFileSync } = require('child_process');

const BASE_URL = process.env.NOCOBASE_URL || 'http://127.0.0.1:13000';
const ACCOUNT = process.env.NOCOBASE_ACCOUNT || 'admin';
const PASSWORD = process.env.NOCOBASE_PASSWORD;

if (!PASSWORD) {
  throw new Error('Set NOCOBASE_PASSWORD or source .env before running this script.');
}

function curlJson(args, body) {
  const finalArgs = ['-s', ...args];
  if (body !== undefined) {
    finalArgs.push('--data', JSON.stringify(body));
  }
  const output = execFileSync('curl', finalArgs, { encoding: 'utf8' });
  if (!output.trim()) return {};
  return JSON.parse(output);
}

function authHeaders(token) {
  return ['-H', 'Content-Type: application/json', '-H', `Authorization: Bearer ${token}`];
}

function signIn() {
  const res = curlJson(
    [
      '-X',
      'POST',
      `${BASE_URL}/api/auth:signIn`,
      '-H',
      'Content-Type: application/json',
      '-H',
      'X-Authenticator: basic',
    ],
    { account: ACCOUNT, password: PASSWORD },
  );
  return res.data.token;
}

function listAll(token, resource) {
  const res = curlJson([`${BASE_URL}/api/${resource}:list?pageSize=200`, ...authHeaders(token)]);
  return res.data || [];
}

function create(token, resource, record) {
  return curlJson(['-X', 'POST', `${BASE_URL}/api/${resource}:create`, ...authHeaders(token)], record).data;
}

const tasks = [
  {
    title: 'S0 输入接收与资料基线建立',
    taskType: '总包澄清',
    priority: '高',
    description: '确认项目资料版本、BOM 原始表、图纸、总包输入资料和当前缺口，建立系统基线。',
    todos: [
      ['登记 BOM、图纸、机会表和总包资料版本', '把所有外部输入资料登记到文件资料表，标明来源、版本、日期和缺口。'],
      ['梳理资料缺口清单', '列出缺图、缺规格、缺数量、缺标准、缺品牌等问题，转入澄清清单。'],
    ],
  },
  {
    title: 'S1 范围识别与总包澄清',
    taskType: '总包澄清',
    priority: '高',
    description: '识别可供范围、不可供范围、技术疑问和商务边界，形成可跟踪澄清项。',
    todos: [
      ['建立总包澄清问题清单', '按技术、商务、范围边界、交付要求分类录入澄清问题。'],
      ['标记影响报价的关键澄清', '把影响价格、交期、供货边界的问题标为高优先级。'],
    ],
  },
  {
    title: 'S2 拆包与采购策略确认',
    taskType: '拆包',
    priority: '高',
    description: '按专业、系统、供应链、交付批次和询价可执行性拆分供货包。',
    todos: [
      ['生成第一版供货包清单', '按建材、机电设备、成套系统、备品备件等维度拆包。'],
      ['确认每个供货包的责任人和优先级', '为每个供货包指定负责人、报价截止日、状态和范围摘要。'],
    ],
  },
  {
    title: 'S3 询价包准备',
    taskType: '询价',
    priority: '高',
    description: '形成供应商可响应的 RFQ 文件包和报价模板，避免供应商因资料不清无法报价。',
    todos: [
      ['准备 RFQ 模板和报价字段', '统一价格、税率、交期、有效期、付款条件、偏差说明等字段。'],
      ['整理技术附件和商务条款', '把图纸、规格、标准、包装、运输、质保要求放入询价包。'],
    ],
  },
  {
    title: 'S4 询价发出与供应商催报',
    taskType: '询价',
    priority: '普通',
    description: '跟单发出询价、记录发送日期、供应商反馈和催报动作。',
    todos: [
      ['发送询价并登记供应商反馈', '每个供应商建立询价记录，记录联系人、发送日期和截止日。'],
      ['每日跟进未回复供应商', '对逾期未回供应商标记无响应或继续催报，保留沟通记录。'],
    ],
  },
  {
    title: 'S5 报价接收与合规检查',
    taskType: '报价汇总',
    priority: '高',
    description: '检查报价金额、币种、税率、交期、有效期、偏差、附件和范围完整性。',
    todos: [
      ['录入供应商报价和附件', '把金额、交期、有效期、条款、偏差、附件来源录入报价表。'],
      ['检查报价完整性', '缺价格、缺交期、缺有效期、缺技术偏差说明的报价不得进入推荐。'],
    ],
  },
  {
    title: 'S6 技术商务评审与推荐',
    taskType: '报价汇总',
    priority: '高',
    description: '形成技术可接受、商务可谈判、风险可说明的推荐方案。',
    todos: [
      ['技术偏差评审', '确认型号替代、参数偏差、品牌替代、成套边界和售后边界。'],
      ['商务比价和供应商推荐', '比较价格、付款、交期、质保、供应商可靠性，标记推荐和备选。'],
    ],
  },
  {
    title: 'S7 对总包报价包提交',
    taskType: '商务跟进',
    priority: '高',
    description: '向总包提交报价总表、范围说明、假设条件、例外项、待澄清问题和风险提示。',
    todos: [
      ['生成对总包报价包', '汇总供货包价格、交期、有效期、包含项、排除项和假设条件。'],
      ['商务提交并登记沟通记录', '记录发送时间、接收人、反馈期限和后续跟进动作。'],
    ],
  },
  {
    title: 'S8 总包反馈与二轮调整',
    taskType: '商务跟进',
    priority: '普通',
    description: '处理总包议价、改范围、补资料、品牌替代、交期压缩等反馈。',
    todos: [
      ['登记总包反馈并分类', '按议价、技术澄清、范围变更、交期调整、资料补充分类。'],
      ['触发二轮询价或二轮澄清', '需要供应商重新确认的内容生成新的跟单待办。'],
    ],
  },
  {
    title: 'S9 成交后采购执行跟进',
    taskType: '交付批次',
    priority: '普通',
    description: '进入订单、排产、催交、质检、包装和国内发运准备。',
    todos: [
      ['建立采购执行节点', '记录订单、预付款、排产、验货、包装、发货等节点。'],
      ['识别长周期和非标风险', '对非标设备、长周期件、需图纸确认件建立催交节奏。'],
    ],
  },
  {
    title: 'S10 国内交付与资料归档',
    taskType: '交付批次',
    priority: '普通',
    description: '完成国内交付批次跟踪、签收、资料归档和供应商评价。',
    todos: [
      ['维护交付批次和物流信息', '记录批次号、计划日期、实际日期、物流单号和签收状态。'],
      ['归档交付资料和供应商评价', '归档合格证、检测报告、装箱单、签收记录和供应商评价。'],
    ],
  },
];

function main() {
  const token = signIn();
  let projects = listAll(token, 'epcProjects');
  let project = projects.find((item) => item.code === 'UNERVEN-DEV-001');
  if (!project) {
    project = create(token, 'epcProjects', {
      code: 'UNERVEN-DEV-001',
      name: 'UNERVEN 可再生能源电站现代化与自动化改造项目',
      contractor: '国内总包方',
      owner: 'UNERVEN',
      country: '委内瑞拉',
      phase: '澄清拆包',
      status: '进行中',
    });
  }

  const existingTasks = listAll(token, 'epcTasks');
  const existingTodos = listAll(token, 'epcTodoItems');
  let createdTasks = 0;
  let createdTodos = 0;

  for (const task of tasks) {
    let taskRecord = existingTasks.find((item) => item.projectId === project.id && item.title === task.title);
    if (!taskRecord) {
      taskRecord = create(token, 'epcTasks', {
        projectId: project.id,
        taskType: task.taskType,
        title: task.title,
        description: task.description,
        status: '待处理',
        priority: task.priority,
        assigneeId: 1,
      });
      createdTasks += 1;
    }

    for (const [title, instruction] of task.todos) {
      const exists = existingTodos.find((item) => item.taskId === taskRecord.id && item.title === title);
      if (!exists) {
        create(token, 'epcTodoItems', {
          taskId: taskRecord.id,
          assigneeId: 1,
          title,
          instruction,
          status: '待处理',
        });
        createdTodos += 1;
      }
    }
  }

  console.log(
    JSON.stringify(
      {
        projectId: project.id,
        createdTasks,
        createdTodos,
        totalTemplateTasks: tasks.length,
        totalTemplateTodos: tasks.reduce((sum, task) => sum + task.todos.length, 0),
      },
      null,
      2,
    ),
  );
}

main();
