-- stg_deel_employment__payroll_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_settings_id,
        icp_id,
        payroll_legal_entity_id,

        -- Strings
        experience_type,
        cycle_type,

        -- Numerics

        -- Booleans
        embedded_payroll_enabled as has_embedded_payroll_enabled,
        is_active as is_payroll_entity_setting_active,
        is_soft_gp_enabled,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deactivated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_settings') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')

)

select *
from final
