-- dim_deel_engage_ats_job_criterias

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats', 'engage']
) }}

with final as (
    select
        crit.job_criterias_id,
        crit.job_id,
        crit.organization_id,
        crit.title,
        crit.description,
        crit.created_at,
        crit.updated_at
    from {{ ref('stg_deel_ats__job_criterias') }} as crit
)

select *
from final
