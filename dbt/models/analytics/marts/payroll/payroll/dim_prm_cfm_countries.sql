-- dim_prm_cfm_countries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
) }}

with prm_cfm as (
    select *
    from {{ ref('int_prm_cfm_countries') }}
    where is_current_data = true
),

/*
    Pulling information about prms and cfms
 */

deel_employee as (
    select
        deel_profile_id,
        deel_work_email,
        name,
        start_date as employee_start_date,
        end_date as employee_end_date,
        end_date is null as is_employee_active_now
    from
        {{ ref('int_deel_employees') }}
),

final as (
    select
        -- IDs
        prm_cfm.unique_key,
        de.deel_profile_id,

        -- Strings
        prm_cfm.country_code,
        prm_cfm.country_name,
        prm_cfm.deel_work_email,
        prm_cfm.manager_type,
        de.name,

        -- Numerics
        -- Booleans
        de.is_employee_active_now,

        -- Dates
        de.employee_start_date,
        de.employee_end_date,
        prm_cfm.ingested_date

        -- Timestamps

    from prm_cfm
        left join deel_employee as de
            on prm_cfm.deel_work_email = de.deel_work_email
)

select *
from final
