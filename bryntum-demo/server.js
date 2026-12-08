import express from 'express';
import mysql from 'mysql2/promise';
import bodyParser from 'body-parser';
import path from 'path';
import 'dotenv/config';

const PORT = process.env.PORT || 3000;
const app = express();
const __dirname = import.meta.dirname;

app.use(express.static(path.join(__dirname, 'public')));
app.use('/bryntum', express.static(path.join(__dirname, 'node_modules/@bryntum')));

app.use(bodyParser.urlencoded({ extended: true }));
app.use(bodyParser.json());

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});

const db = mysql.createPool({
  host: process.env.HOST,
  user: process.env.MYSQL_USER,
  password: process.env.PASSWORD,
  database: process.env.DATABASE,
});

app.get('/load', async (req, res) => {
  try {
    const [[tasks], [dependencies]] = await Promise.all([
      db.query('SELECT * FROM tasks'),
      db.query('SELECT * FROM dependencies'),
    ]);

    res.send({
      success: true,
      tasks: {
        rows: tasks,
      },
      dependencies: {
        rows: dependencies,
      },
    });
  } catch (error) {
    res.send({
      success: false,
      message: error.message,
    });
  }
});

app.post('/sync', async function (req, res) {
  const { requestId, tasks, dependencies } = req.body;
  try {
    const response = { requestId, success: true };
    if (tasks) {
      const rows = await applyTableChanges('tasks', tasks);
      if (rows) {
        response.tasks = { rows };
      }
    }
    if (dependencies) {
      const rows = await applyTableChanges('dependencies', dependencies);
      if (rows) {
        response.dependencies = { rows };
      }
    }
    res.send(response);
  } catch (error) {
    res.send({
      requestId,
      success: false,
      message: error.message,
    });
  }
});

async function applyTableChanges(table, changes) {
  let rows;
  if (changes.added) {
    rows = await createOperation(changes.added, table);
  }
  if (changes.updated) {
    await updateOperation(changes.updated, table);
  }
  if (changes.removed) {
    await deleteOperation(changes.removed, table);
  }
  return rows;
}

function createOperation(added, table) {
  return Promise.all(
    added.map(async (record) => {
      const { $PhantomId, baselines, from, to, segments, ...data } = record;
      const [result] = await db.query('INSERT INTO ?? set ?', [table, data]);
      return { $PhantomId, id: result.insertId };
    })
  );
}

function updateOperation(updated, table) {
  return Promise.all(
    updated.map(({ $PhantomId, id, baselines, from, to, segments, ...data }) => {
      return db.query('UPDATE ?? set ? where id = ?', [table, data, id]);
    })
  );
}

function deleteOperation(deleted, table) {
  return db.query(
    `DELETE FROM ${table} WHERE id in (?)`,
    deleted.map(({ id }) => id)
  );
}

export default db;
