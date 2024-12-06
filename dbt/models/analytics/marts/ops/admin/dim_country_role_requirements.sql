-- dim_country_role_requirements.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with country_role_requirements as (
    select *
    from {{ ref('int_country_role_requirements') }}
),

final as (
    select
        -- IDs
        r.unique_key,
        r.assignment_id,

        -- Strings
        r.country_code,
        r.assignment_name,
        r.assignment_team,
        r.assignment_type,

        -- Numerics
        r.gp_active_contracts,
        r.eor_active_contracts,
        r.ic_active_contracts,
        r.peo_active_contracts,
        -- Booleans
        r.is_required
        -- Dates
        -- Timestamps

    from
        country_role_requirements as r
)

select *
from final
