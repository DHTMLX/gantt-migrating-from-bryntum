# Bryntum Gantt Demo

This is a demo application showcasing Bryntum Gantt chart with a Node.js/Express backend and MySQL database.

## Quick Start

1. Run `npm install` (see [Installation](#installation) section)
2. Set up MySQL database using `setup.sql` file
3. Create `.env` file with your database credentials
4. Run `npm start`
5. Open `http://localhost:1337` in your browser

## Prerequisites

Before running this project, ensure you have the following installed:

- **Node.js** >= 20.0.0
- **npm** (comes with Node.js)
- **MySQL Server** (v5.7 or higher recommended)
- **MySQL Workbench** (optional, but recommended for easier database management)

## Installation

This demo uses the **Community** tier of Bryntum Gantt (`@bryntum/gantt-community`), which is free and MIT-licensed. Since version 8.0, Bryntum publishes Bryntum Gantt on the public npm registry in three tiers:

- `@bryntum/gantt-community` - the free feature set
- `@bryntum/gantt-core` - Community plus the licensed Core features
- `@bryntum/gantt-enterprise` - every feature

The Core and Enterprise tiers are commercial. To check which tier holds a feature, see Bryntum's [feature availability guide](https://bryntum.com/docs/guide/Gantt/basics/feature-availability).

Install the project dependencies:

```bash
npm install
```

This will install:

- `@bryntum/gantt-community` - Bryntum Gantt and the Bryntum packages it is built on
- `express` - Web server framework
- `mysql2` - MySQL database driver
- `body-parser` - Request body parsing middleware
- `dotenv` - Environment variables management
- `nodemon` - Development server with auto-reload

The app has no build step. `server.js` serves the Bryntum packages from `node_modules/@bryntum` at `/bryntum`, and the import map in `public/index.html` resolves the `@bryntum/...` imports to these files.

## Database Setup

### Setting up MySQL Database Locally

1. **Download and install MySQL Server and MySQL Workbench** from the [MySQL community downloads page](https://dev.mysql.com/downloads/).

   - If you're using Windows, you can use the MySQL Installer to download both products
   - Use the default configurations when configuring MySQL Server and Workbench
   - Make sure to configure the MySQL Server to start at system startup for convenience
   - **Remember your root password** - you'll need it later

2. **Open MySQL Workbench** desktop application and connect to your local MySQL Server instance.

### Creating the Database and Tables

**Via MySQL Workbench:**

1. Open MySQL Workbench and connect to your MySQL Server
2. Open the `setup.sql` file from this project
3. Execute the entire script (press the lightning bolt button)
4. The script will create the database, tables, and insert sample data

**Via Command Line:**

```bash
mysql -u root -p < setup.sql
```

Enter your MySQL password when prompted.

**Manual Option:** Execute the following queries step by step in MySQL Workbench or via MySQL CLI:

```bash
mysql -u root -p
```

#### 1. Create Database

```sql
CREATE DATABASE IF NOT EXISTS dhtmlx;
```

#### 2. Select Database

```sql
USE dhtmlx;
```

#### 3. Create Tasks Table

```sql
CREATE TABLE `tasks`
(
    `id`                     int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `parentId`               int(11)               DEFAULT NULL,
    `name`                   varchar(255)          DEFAULT NULL,
    `startDate`              datetime              DEFAULT NULL,
    `endDate`                datetime              DEFAULT NULL,
    `effort`                 float(11, 2)          DEFAULT NULL,
    `effortUnit`             varchar(255)          DEFAULT 'hour',
    `duration`               float(11, 2) unsigned DEFAULT NULL,
    `durationUnit`           varchar(255)          DEFAULT 'day',
    `percentDone`            float(11, 2) unsigned DEFAULT 0,
    `schedulingMode`         varchar(255)          DEFAULT 'Normal',
    `note`                   text                  DEFAULT NULL,
    `constraintType`         varchar(255)          DEFAULT NULL,
    `constraintDate`         datetime              DEFAULT NULL,
    `manuallyScheduled`      tinyint               DEFAULT 0,
    `unscheduled`            tinyint               DEFAULT 0,
    `ignoreResourceCalendar` tinyint               DEFAULT 0,
    `effortDriven`           tinyint               DEFAULT 0,
    `inactive`               tinyint               DEFAULT 0,
    `cls`                    varchar(255)          DEFAULT NULL,
    `iconCls`                varchar(255)          DEFAULT NULL,
    `color`                  varchar(255)          DEFAULT NULL,
    `parentIndex`            int(11)               DEFAULT 0,
    `expanded`               tinyint               DEFAULT 0,
    `calendar`               int(11)               DEFAULT NULL,
    `deadline`               datetime              DEFAULT NULL,
    `direction`              varchar(255)          DEFAULT NULL,
    INDEX (`parentId`),
    CONSTRAINT `fk_tasks_tasks` FOREIGN KEY (`parentId`) REFERENCES `tasks` (`id`) ON DELETE CASCADE,
    INDEX (`calendar`)
) ENGINE = INNODB AUTO_INCREMENT = 1;
```

#### 4. Create Dependencies Table

```sql
CREATE TABLE `dependencies`
(
    `id`        int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `fromEvent` int(11)      DEFAULT NULL,
    `toEvent`   int(11)      DEFAULT NULL,
    `type`      int(11)      DEFAULT 2,
    `cls`       varchar(255) DEFAULT NULL,
    `lag`       float(11, 2) DEFAULT 0,
    `lagUnit`   varchar(255) DEFAULT 'day',
    `active`    tinyint      DEFAULT 1,
    `fromSide`  varchar(255) DEFAULT NULL,
    `toSide`    varchar(255) DEFAULT NULL,
    INDEX (`fromEvent`),
    CONSTRAINT `fk_dependencies_tasks` FOREIGN KEY (`fromEvent`) REFERENCES `tasks` (`id`) ON DELETE CASCADE,
    INDEX (`toEvent`),
    CONSTRAINT `fk_dependencies_tasks1` FOREIGN KEY (`toEvent`) REFERENCES `tasks` (`id`) ON DELETE CASCADE
) ENGINE = INNODB AUTO_INCREMENT = 1;
```

### Adding Initial Data

Now add some example tasks and dependencies to test the Gantt chart:

#### Populate Tasks Table

```sql
-- Root project
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (1, NULL, 'Project #1', '2022-11-05 00:00:00', 10, 'day', 0.8);

-- Level 1 tasks
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (2, 1, 'Task #1', '2022-11-05 00:00:00', 6, 'day', 0.5);

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (3, 1, 'Task #2', '2022-11-07 00:00:00', 8, 'day', 0.7);

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (4, 1, 'Task #3', '2022-11-13 00:00:00', 2, 'day', 0);

-- Subtasks for Task #1
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (5, 2, 'Task #1.1', '2022-11-05 00:00:00', 3, 'day', 0.34);

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (6, 2, 'Task #1.2', '2022-11-08 00:00:00', 3, 'day', 0.5);

-- Subtasks for Task #2
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (7, 3, 'Task #2.1', '2022-11-07 00:00:00', 3, 'day', 0.2);

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone)
VALUES (8, 3, 'Task #2.2', '2022-11-10 00:00:00', 5, 'day', 0.9);
```

#### Populate Dependencies Table

```sql
-- Task #1.1 -> Task #1.2 (Finish-to-Start)
INSERT INTO `dependencies` (id, fromEvent, toEvent, type)
VALUES (1, 5, 6, 2);

-- Task #2.1 -> Task #2.2 (Finish-to-Start)
INSERT INTO `dependencies` (id, fromEvent, toEvent, type)
VALUES (2, 7, 8, 2);
```

#### Verify Data

You can verify the data was inserted correctly by running:

```sql
SELECT * FROM tasks;
SELECT * FROM dependencies;
```

## Environment Configuration

Create a `.env` file in the root directory of the project. Then add the following configuration (update values according to your MySQL setup):

```env
HOST=localhost
MYSQL_USER=root
PASSWORD=your_mysql_root_password
DATABASE=dhtmlx
PORT=1337
```

**Important:** Replace `your_mysql_root_password` with the actual password you set during MySQL installation.

## Running the Application

### Start the Server

```bash
npm start
```

The server will start on port 1337 (or the port specified in your `.env` file). You should see:

```
Server is running on port 1337
```

### Access the Application

Open your web browser and navigate to:

```
http://localhost:1337
```

You should see the Bryntum Gantt chart displaying the tasks and dependencies you inserted into the database.
