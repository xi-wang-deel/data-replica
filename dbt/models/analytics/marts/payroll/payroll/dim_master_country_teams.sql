-- dim_master_country_teams.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with master_countries as (
    select *
    from {{ ref('int_deel_master_country_teams') }}
),

final as (
    select
        -- IDs
        unique_key,
        deel_profile_id,

        -- Strings
        country_code,
        country_name,
        region,
        sub_region,
        deel_work_email,
        manager_type,
        name,

        -- Numerics
        -- Booleans
        is_active_now,

        -- Dates
        start_date,
        end_date,

        -- Timestamps
        data_ingested_at

    from master_countries
)

select *
from final





