-- stg_deel_payroll_control_center__payroll_tracking_cycles.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_control_center',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as pcc_payroll_tracking_cycles_id,
        legal_entity_id,
        cycle_id,
        payroll_settings_id,
        payroll_calendar_id,

        -- Strings
        legal_entity_name,
        legal_entity_country,
        experience_type,
        cycle_type,
        payment_method,
        cycle_current_version,
        cycle_category,
        cyclecurrentversion, -- 2 fields named this, which is right?

        -- Numerics
        -- Booleans
        is_new,
        is_done,

        -- Dates
        cycle_start,
        cycle_end,

        -- Timestamps
        started_at,
        completed_at,
        created_at,
        updated_at,
        pay_date

        -- Semi-structured data

    from {{ source('deel_payroll_control_center', 'payroll_tracking_cycles') }}
    where _fivetran_deleted = false
     and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
     and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}

select *
from final
