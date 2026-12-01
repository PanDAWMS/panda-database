-- patch to be used to upgrade from version 0.1.10

SET search_path = doma_panda,public;

-- ===============================================
-- Relax locality check per dataset: track when a dataset was last frozen,
-- separately from when it was first frozen (ATLASPANDA-1936)
-- ===============================================

ALTER TABLE jedi_datasets ADD COLUMN IF NOT EXISTS lastfrozentime timestamp;

COMMENT ON COLUMN jedi_datasets.lastfrozentime IS 'Set every time the record is frozen. FROZENTIME keeps when it was frozen first. Both are unset once the record is no longer frozen';

-- =========================
-- Version bump
-- =========================
UPDATE doma_panda.pandadb_version
SET major = 0, minor = 1, patch = 11
WHERE component = 'PanDA';
