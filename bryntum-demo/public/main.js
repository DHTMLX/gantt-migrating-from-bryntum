import { Gantt, ProjectModel } from '@bryntum/gantt-community';

const project = new ProjectModel({
  taskStore: {
    transformFlatData: true,
  },
  loadUrl: '/load', // URL for data loading
  syncUrl: '/sync', // URL for data saving
  autoLoad: true,
  autoSync: true,
});

const gantt = new Gantt({
  appendTo: document.body,
  project,
  columns: [{ type: 'name', width: 250, text: 'Tasks' }, { type: 'startdate' }, { type: 'duration' }],
});
