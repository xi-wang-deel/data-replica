-- int_entity_employee_sync.sql

{{
  config(
    materialized = 'table',
    unique_key = 'legal_entity_id',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        ipv.legal_entity_id,

        -- Strings
        ipv.value as employee_sync_type,
        ip.default_value as employee_sync_type_default_value,
        ipv_mode.value as employee_sync_mode,
        ip_mode.default_value as employee_sync_mode_default_value,
        pit.country_code,
        pit.vendor,

        -- Numerics

        -- Booleans
        -- Dates
        -- Timestamps
        ipv.updated_at as employee_sync_type_created_at,
        ipv_mode.updated_at as employee_sync_mode_created_at

    from {{ ref('stg_deel_payroll_data_sync_hub__integration_parameter_values') }} as ipv
        inner join {{ ref('stg_deel_payroll_data_sync_hub__integration_parameters') }} as ip
            on ipv.integration_parameter_id = ip.integration_parameter_id
        inner join {{ ref('stg_deel_payroll_data_sync_hub__payroll_integrations') }} as pit
            on ip.payroll_integration_id = pit.payroll_integration_id
        inner join {{ ref('stg_deel_payroll_data_sync_hub__integration_parameter_values') }} as ipv_mode
            on ipv.legal_entity_id = ipv_mode.legal_entity_id
        inner join {{ ref('stg_deel_payroll_data_sync_hub__integration_parameters') }} as ip_mode
            on
                ipv_mode.integration_parameter_id = ip_mode.integration_parameter_id
                and ip_mode.key = 'employee_sync_mode'
    where
        ip.key = 'employee_sync_type'
        and ipv.value = 'FULL'
        and ipv.legal_entity_id is not null
        and ipv_mode.value in ('MANUAL', 'AUTOMATIC')
)

select *
from final
