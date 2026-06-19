-- migrating to the DHTMLX Gantt

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS `gantt_tasks`;
DROP TABLE IF EXISTS `gantt_links`;

-- create two tables
CREATE TABLE `gantt_tasks`
(
    `id`         int(11)      NOT NULL AUTO_INCREMENT,
    `text`       varchar(255) NOT NULL,
    `start_date` datetime     NOT NULL,
    `end_date`   datetime     NOT NULL,
    `duration`   int(11)      NOT NULL,
    `progress`   float        NOT NULL,
    `parent`     int(11)      NOT NULL,
    `constraint_type` varchar(20)  DEFAULT 'asap',
    `constraint_date` datetime     DEFAULT NULL,
    PRIMARY KEY (`id`)
);

CREATE TABLE `gantt_links`
(
    `id`     int(11)    NOT NULL AUTO_INCREMENT,
    `source` int(11)    NOT NULL,
    `target` int(11)    NOT NULL,
    `type`   varchar(1) NOT NULL,
    PRIMARY KEY (`id`)
);

-- migrate the data from the existing tables to the newly created ones
INSERT INTO gantt_tasks (
    `id`,
    `text`,
    `start_date`,
    `end_date`,
    `duration`,
    `progress`,
    `parent`,
    `constraint_type`,
    `constraint_date`
)
SELECT
    `id`,
    `name`,
    `startDate`,
    DATE_ADD(`startDate`, INTERVAL `duration` DAY),
    `duration`,
    `percentDone`,
    IFNULL(`parentId`, 0),
    CASE `constraintType`
        WHEN 'assoonaspossible' then 'asap'
        WHEN 'aslateaspossible' then 'alap'
        WHEN 'startnoearlierthan' then 'snet'
        WHEN 'startnolaterthan' then 'snlt'
        WHEN 'finishnoearlierthan' then 'fnet'
        WHEN 'finishnolaterthan' then 'fnlt'
        WHEN 'muststarton' then 'mso'
        WHEN 'mustfinishon' then 'mfo'
        ELSE 'asap'
    END,
    `constraintDate`
FROM tasks;

INSERT INTO gantt_links (`id`, `source`, `target`, `type`)
SELECT 
    `id`, 
    `fromEvent`, 
    `toEvent`,
    CASE `type`
        WHEN 0 then '1'
        WHEN 1 then '3' 
        WHEN 2 then '0'
        WHEN 3 then '2'
        ELSE '0'
    END
FROM dependencies;

SELECT * FROM gantt_tasks;
SELECT * FROM gantt_links;