import { Plugin } from '@nocobase/server';

const EPC_COLLECTIONS = [
  'epcProjects',
  'epcBomItems',
  'epcSupplyPackages',
  'epcPackageItems',
  'epcClarifications',
  'epcTasks',
  'epcTodoItems',
  'epcSuppliers',
  'epcInquiries',
  'epcQuotes',
  'epcDeliveryBatches',
  'epcDocuments',
];

const CRUD_ACTIONS = ['list', 'get', 'create', 'update', 'destroy'];

export class PluginDeliveryServer extends Plugin {
  async afterAdd() {}

  async beforeLoad() {}

  async load() {
    for (const collection of EPC_COLLECTIONS) {
      (this as any).app.acl.allow(collection, CRUD_ACTIONS, 'loggedIn');
    }
    await (this as any).app.db.getRepository('collections').db2cmCollections(EPC_COLLECTIONS);
  }

  async install() {}

  async afterEnable() {}

  async afterDisable() {}

  async remove() {}
}

export default PluginDeliveryServer;
