-- Restore Sardine Ball affinity for Tiger Cod. - Temporary fix until corrected upstream
-- Source: https://wiki.ffo.jp/html/1100.html
-- Power 2 is consistent with existing bait affinities; exact retail weighting is unverified.
-- Preserve an upstream correction if the entry is added later.
INSERT IGNORE INTO `fishing_bait_affinity` (`baitid`, `fishid`, `power`) VALUES (16996, 4483, 2);
