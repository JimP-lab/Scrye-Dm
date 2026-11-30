-- Regression checks: each selected table has exactly one SELECT-capable
-- policy, limited to authenticated users reading their own rows.
-- Run with the database read-query tool; both passed values must be true.
WITH expected(table_name, policy_name) AS (
  VALUES
    ('feature_requests', 'read all feature requests'),
    ('feature_votes', 'read all votes')
)
SELECT e.table_name,
       count(p.policyname) = 1
       AND bool_and(p.policyname = e.policy_name)
       AND bool_and(p.roles = ARRAY['authenticated']::name[])
       AND bool_and(
         regexp_replace(p.qual, '\s+', '', 'g') =
         '((SELECTauth.uid()ASuid)=user_id)'
       ) AS passed
FROM expected e
LEFT JOIN pg_policies p
  ON p.schemaname = 'public'
 AND p.tablename = e.table_name
 AND p.cmd IN ('SELECT', 'ALL')
GROUP BY e.table_name
ORDER BY e.table_name;