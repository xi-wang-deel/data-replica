{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with manager_sequence_number as (
select distinct
    organization_id,
    profile_id,
    organization_profile_id,
    created_at,
    row_number() over (partition by organization_id order by created_at) as sequence_number_of_manager_per_org
from {{ active_snapshot('organization_profile_snapshot') }}
where role = 'MANAGER'
and dbt_valid_to is null -- only the last active records
)

select
    op.organization_profile_id,
    op.profile_id,
    op.organization_id,
    op.role,
    op.created_at,
    op.updated_at,
    op.deleted_at,
    op.department,
    msn.sequence_number_of_manager_per_org
from {{ active_snapshot('organization_profile_snapshot') }} op
left join manager_sequence_number msn on msn.profile_id = op.profile_id
    and msn.organization_profile_id = msn.organization_profile_id