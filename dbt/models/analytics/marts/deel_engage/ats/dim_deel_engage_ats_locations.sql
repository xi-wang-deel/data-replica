-- dim_deel_engage_ats_locations

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'ats','engage']
) }}

with final as (
    select
        jl.job_locations_id,
        jl.organization_id,
        jl.location_id,
        jl.job_id,
        jl.created_at as job_locations_created_at,
        l.location_group_id,
        l.province_or_region_text,
        l.name,
        l.city,
        l.country_code,
        l.is_remote,
        l.created_at as locations_created_at
    from {{ ref('stg_deel_ats__job_locations') }} as jl
        left join {{ ref('stg_deel_ats__locations') }} as l
            on jl.location_id = l.locations_id
)

select *
from final
