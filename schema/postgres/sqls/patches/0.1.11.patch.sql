-- patch to be used to upgrade from version 0.1.10

SET search_path = doma_panda,public;

-- ===============================================
-- Include "key" in the primary key of worker_node_metrics and
-- worker_node_metrics_by_queue. Each collection run inserts one "jobs" row
-- and one "workers" row per (site[, panda_queue], host_name) with the same
-- timestamp (the column DEFAULT is evaluated once per statement, not once
-- per row), so without "key" in the primary key those two rows collide as
-- duplicates even though they are both valid, distinct records.
-- ===============================================

ALTER TABLE worker_node_metrics DROP CONSTRAINT worker_node_metrics_pkey;
ALTER TABLE worker_node_metrics ADD PRIMARY KEY (site, host_name, key, timestamp);

ALTER TABLE worker_node_metrics_by_queue DROP CONSTRAINT worker_node_metrics_by_queue_pkey;
ALTER TABLE worker_node_metrics_by_queue ADD PRIMARY KEY (site, panda_queue, host_name, key, timestamp);

SET search_path = doma_pandameta,public;

-- ===============================================
-- Widen users.dn: 150 chars was too short for some real DNs
-- (ORA-12899 on Oracle, e.g. a 155-char DN)
-- ===============================================

ALTER TABLE users ALTER COLUMN dn TYPE varchar(255);

SET search_path = doma_pandabigmon,public;

-- ===============================================
-- Index all_requests_daily on qtime. Before serving a page BigMon counts the
-- sender's requests of the last hour in this table. Oracle partitions it by
-- day on qtime; without the index Postgres reads the whole table each time.
-- ===============================================

CREATE INDEX IF NOT EXISTS all_requests_daily_qtime_idx ON all_requests_daily (qtime);

SET search_path = doma_panda,public;

-- =========================
-- Version bump
-- =========================
UPDATE doma_panda.pandadb_version
SET major = 0, minor = 1, patch = 11
WHERE component = 'PanDA';
