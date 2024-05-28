-- stg_deel_employment__payroll_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with payroll_settings as (
    select
        ps.*,
        case
            when ps.deactivated_at is not null then ps.deactivated_at
            when ps.deactivated_at is null and ps.is_active = false then ps.updated_at
        end as deactivated_at,
        row_number() over (partition by ps.payroll_legal_entity_id order by ps.is_active desc, ps.created_at desc) as setting_order
    from {{ source('deel_employment', 'payroll_settings') }} as ps
        left join {{ ref('bad_entities_data') }} as be
            on ps.payroll_legal_entity_id = be.entity_id
    where
        ps._fivetran_deleted = false
        and {{ filter_out_test_entity_id('ps.payroll_legal_entity_id') }}
        and be.entity_id is null
),

final as (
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
        iff(setting_order = 1, true, false) as is_latest_payroll_setting,
        is_soft_gp_enabled,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deactivated_at,
        _fivetran_synced

        -- Semi-structured data

    from payroll_settings
)

select *
from final
