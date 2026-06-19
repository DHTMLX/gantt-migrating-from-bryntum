-- Bryntum Gantt Demo - Database Setup Script
-- Run this script in MySQL Workbench or MySQL CLI to set up the database

-- Create database
CREATE DATABASE IF NOT EXISTS dhtmlx;

-- Use the database
USE dhtmlx;

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS `dependencies`;
DROP TABLE IF EXISTS `tasks`;

-- Create tasks table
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

-- Create dependencies table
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

-- Insert sample data

-- Root project
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType)
VALUES (1, NULL, 'Project #1', '2026-11-05 00:00:00', 10, 'day', 0.8, 'assoonaspossible');

-- Level 1 tasks
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType)
VALUES (2, 1, 'Task #1', '2026-11-05 00:00:00', 6, 'day', 0.5, 'assoonaspossible');

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType, constraintDate)
VALUES (3, 1, 'Task #2', '2026-11-07 00:00:00', 8, 'day', 0.7, 'startnoearlierthan', '2026-11-07 00:00:00');

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType, constraintDate)
VALUES (4, 1, 'Task #3', '2026-11-13 00:00:00', 2, 'day', 0, 'muststarton', '2026-11-15 00:00:00');

-- Subtasks for Task #1
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType)
VALUES (5, 2, 'Task #1.1', '2026-11-05 00:00:00', 3, 'day', 0.34, 'assoonaspossible');

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType)
VALUES (6, 2, 'Task #1.2', '2026-11-08 00:00:00', 3, 'day', 0.5, 'assoonaspossible');

-- Subtasks for Task #2
INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType, constraintDate)
VALUES (7, 3, 'Task #2.1', '2026-11-07 00:00:00', 3, 'day', 0.2, 'finishnolaterthan', '2026-11-10 00:00:00');

INSERT INTO `tasks` (id, parentId, name, startDate, duration, durationUnit, percentDone, constraintType)
VALUES (8, 3, 'Task #2.2', '2026-11-10 00:00:00', 5, 'day', 0.9, 'assoonaspossible');

-- Insert dependencies
INSERT INTO `dependencies` (id, fromEvent, toEvent, type)
VALUES (1, 5, 6, 2);

INSERT INTO `dependencies` (id, fromEvent, toEvent, type)
VALUES (2, 7, 8, 2);

-- Verify data
SELECT * FROM tasks;
SELECT * FROM dependencies;
