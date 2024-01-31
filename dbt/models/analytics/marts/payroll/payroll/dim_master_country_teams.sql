-- dim_master_country_teams.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with country_assigned as (
    select *
    from {{ ref('int_deel_master_country_teams') }}
),

prm_dimensions as (
    select
        deel_profile_id,
        name,
        start_date,
        end_date,
        end_date is null as is_active_now
    from {{ ref('int_deel_employees') }}
),

final as (
    select
        -- IDs
        ca.unique_key,
        ca.prm_deel_profile_id,
        ca.prm_backup_deel_profile_id,
        ca.cfm_deel_profile_id,

        -- Strings
        ca.country_code,
        ca.country_name,
        ca.region,
        ca.sub_region,
        ca.prm_email,
        ca.prm_backup_email,
        ca.cfm_email,
        prm.name as prm_name,

        -- Numerics
        -- Booleans
        prm.is_active_now as prm_is_active_now,

        -- Dates
        prm.start_date as prm_start_date,
        prm.end_date as prm_end_date,

        -- Timestamps
        ca.data_ingested_at

    from country_assigned ca
        left join prm_dimensions prm
            on ca.prm_deel_profile_id = prm.deel_profile_id
)

select *
from final





