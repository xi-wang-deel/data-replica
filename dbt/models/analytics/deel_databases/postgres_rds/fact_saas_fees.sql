{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select
    t.saasfees_id as saas_fees_id,
    t.contract_id,
    t.team_id,
    t.organization_id,
    t.profile_id,
    t.type,
    t.amount,
    t.reason_for_trial,
    t.trial_end_at,
    t.created_at,
    t.updated_at,
    t.deleted_at
from
     {{ active_snapshot('saasfees_snapshot') }} as t
