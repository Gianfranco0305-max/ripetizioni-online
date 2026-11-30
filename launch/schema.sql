-- Dedicated D1 database. Apply only to Ripeti, never to existing apps.
CREATE TABLE IF NOT EXISTS leads (
 id INTEGER PRIMARY KEY,
 email TEXT NOT NULL CHECK(length(email)<=254),
 role TEXT NOT NULL CHECK(role IN ('student','tutor','ambassador','partner')),
 city TEXT NOT NULL,
 source TEXT NOT NULL,
 privacy_version TEXT NOT NULL,
 created_at TEXT NOT NULL,
 UNIQUE(email,role)
);
CREATE INDEX IF NOT EXISTS leads_created ON leads(created_at);
-- Only private dashboard/administrative access; never expose this view as a public API.
CREATE VIEW IF NOT EXISTS daily_conversions AS
 SELECT substr(created_at,1,10) AS day,role,source,count(*) AS leads
 FROM leads GROUP BY day,role,source;
-- Operator: configure deletion/retention procedure before opening signups.
-- No data about age verification, health, students under 18 or social profiles is collected here.
