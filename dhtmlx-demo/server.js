import express from 'express';
import mysql from 'mysql2/promise';
import bodyParser from 'body-parser';
import dateFormat from 'date-format-lite';
import path from 'path';
import 'dotenv/config';

const PORT = process.env.PORT || 3000;
const app = express();
const __dirname = import.meta.dirname;

if (process.env.NODE_ENV === 'production') {
  app.use(express.static(path.join(__dirname, 'dist')));
}

app.use(bodyParser.urlencoded({ extended: true }));

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
});

const db = mysql.createPool({
  host: process.env.HOST,
  user: process.env.MYSQL_USER,
  password: process.env.PASSWORD,
  database: process.env.DATABASE,
});

app.get('/data', async (req, res) => {
  try {
    const [[tasks], [links]] = await Promise.all([
      db.query('SELECT * FROM gantt_tasks'),
      db.query('SELECT * FROM gantt_links'),
    ]);

    for (let i = 0; i < tasks.length; i++) {
      tasks[i].start_date = tasks[i].start_date.format("YYYY-MM-DD hh:mm:ss");
      tasks[i].end_date = tasks[i].end_date.format("YYYY-MM-DD hh:mm:ss");
      tasks[i].constraint_date = tasks[i].constraint_date ? tasks[i].constraint_date.format("YYYY-MM-DD hh:mm:ss") : null;
    }    

    res.json({
      tasks,
      links,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
});

// add a new task
app.post("/data/task", (req, res) => {
  let task = getTask(req.body);
  const { text, start_date, end_date, duration, progress, parent, constraint_type, constraint_date } = task;

  db.query("INSERT INTO gantt_tasks(text, start_date, end_date, duration, progress, parent, constraint_type, constraint_date)"
      + " VALUES (?,?,?,?,?,?,?,?)",
      [text, start_date, end_date, duration, progress, parent, constraint_type, constraint_date])
  .then(result => {
      sendResponse(res, "inserted", result.insertId);
  })
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});

// update a task
app.put("/data/task/:id", (req, res) => {
  let sid = req.params.id,
      task = getTask(req.body);
  const { text, start_date, end_date, duration, progress, parent, constraint_type, constraint_date } = task;
  
  db.query("UPDATE gantt_tasks SET text = ?, start_date = ?, end_date = ?, "
      + "duration = ?, progress = ?, parent = ?, constraint_type = ?, constraint_date = ? WHERE id = ?",
      [text, start_date, end_date, duration, progress, parent, constraint_type, constraint_date, sid])
  .then(result => {
      sendResponse(res, "updated");
  }) 
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});


// delete a task
app.delete("/data/task/:id", (req, res) => {
  let sid = req.params.id;
  db.query("DELETE FROM gantt_tasks WHERE id = ?", [sid])
  .then(result => {
      sendResponse(res, "deleted");
  })
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});

// add a link
app.post("/data/link", (req, res) => {
  let link = getLink(req.body);
  const { source, target, type } = link;

  db.query("INSERT INTO gantt_links(source, target, type) VALUES (?,?,?)",
      [source, target, type])
  .then(result => {
      sendResponse(res, "inserted", result.insertId);
  })
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});

// update a link
app.put("/data/link/:id", (req, res) => {
  let sid = req.params.id;
  const { source, target, type } = req.body;

  db.query("UPDATE gantt_links SET source = ?, target = ?, type = ? WHERE id = ?",
      [source, target, type, sid])
  .then(result => {
      sendResponse(res, "updated");
  })
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});

// delete a link
app.delete("/data/link/:id", (req, res) => {
  let sid = req.params.id;
  db.query("DELETE FROM gantt_links WHERE id = ?", [sid])
  .then(result => {
      sendResponse(res, "deleted");
  })
  .catch(error => {
      sendResponse(res, "error", null, error);
  });
});


function getTask(data) {
  return {
      text: data.text,
      start_date: data.start_date.date("YYYY-MM-DD hh:mm:ss"),
      end_date: data.end_date.date("YYYY-MM-DD hh:mm:ss"),
      duration: data.duration,
      progress: data.progress || 0,
      parent: data.parent,
      constraint_type: data.constraint_type || 'asap',  
      constraint_date: data.constraint_date || null 
  };
}

function getLink(data) {
  return {
      source: data.source,
      target: data.target,
      type: data.type
  };
}

function sendResponse(res, action, tid, error) {

  if (action == "error")
      console.log(error);

  let result = {
      action: action
  };
  if (tid !== undefined && tid !== null)
      result.tid = tid;

  res.send(result);
}

export default db;
