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
        ps.id as payroll_settings_id,
        ps.icp_id,
        ps.payroll_legal_entity_id,

        -- Strings
        ps.experience_type,
        ps.cycle_type,

        -- Numerics

        -- Booleans
        ps.embedded_payroll_enabled as has_embedded_payroll_enabled,
        ps.is_active as is_payroll_entity_setting_active,
        ps.is_soft_gp_enabled,

        -- Dates

        -- Timestamps
        ps.created_at,
        ps.updated_at,
        case
            when ps.deactivated_at is not null then ps.deactivated_at
            when ps.deactivated_at is null and ps.is_active = false then ps.updated_at
            else null
        end as deactivated_at,
        ps._fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_settings') }} as ps
        left join {{ ref('bad_entities_data') }} as be
            on ps.payroll_legal_entity_id = be.entity_id
    where
        ps._fivetran_deleted = false
        and {{ filter_out_test_entity_id('ps.payroll_legal_entity_id') }}
        and be.entity_id is null
)

select *
from final
