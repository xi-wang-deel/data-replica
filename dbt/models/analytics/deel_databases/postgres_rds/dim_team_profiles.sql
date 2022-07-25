{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly"]
) }}

select
    te.profile_id,
    te.team_id,
    te.role,
    te.approver,
    te.has_item_approver,
    te.has_item_adjuster,
    te._fivetran_deleted,
    te._fivetran_synced
from
    {{ active_snapshot('team_profile_snapshot') }} te
