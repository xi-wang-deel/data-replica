-- stg_deel_employment__payroll_settings.sql

{{
  config(
    materialized = 'table',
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
        ps.deactivated_by as deactivated_by_user_id,
        ps.payroll_package_policy_id,

        -- Strings
        ps.name as payroll_settings_name,
        ps.experience_type,
        ps.cycle_type,
        ps.deactivation_reason,
        ps.deactivation_subreason,
        ps.deactivation_reason_additional_details,

        -- Numerics

        -- Booleans
        ps.embedded_payroll_enabled as has_embedded_payroll_enabled,
        ps.is_active as is_payroll_entity_setting_active,
        iff(row_number() over (partition by ps.payroll_legal_entity_id order by ps.is_active desc, ps.created_at desc) = 1, true, false)
            as is_latest_payroll_setting,
        ps.is_soft_gp_enabled,

        -- Dates

        -- Timestamps
        ps.created_at::timestamp_ntz as created_at,
        ps.updated_at::timestamp_ntz as updated_at,
        case
            when ps.deactivated_at is not null then ps.deactivated_at::timestamp_ntz
            when ps.deactivated_at is null and ps.is_active = false then ps.updated_at::timestamp_ntz
        end as deactivated_at,
        ps._fivetran_synced::timestamp_ntz as _fivetran_synced

        -- Semi-structured data

    from {{ ref('deel_employment__payroll_settings_snapshot') }} as ps
    where
        ps._fivetran_deleted = false
        and {{ filter_out_test_entity_id('ps.payroll_legal_entity_id') }}
        -- removing klarna fake entities
        and ps.payroll_legal_entity_id not in ('55062', '44091')
        and ps.dbt_valid_to is null
)

select *
from final
