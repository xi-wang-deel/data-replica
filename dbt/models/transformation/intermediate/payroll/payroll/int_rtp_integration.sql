-- int_rtp_integration.sql

{{
  config(
    materialized = 'table',
    unique_key = 'integration_parameter_value_id',
    schema = 'payroll',
    tags = ['daily']
  )
}}


with final as (
    select
        -- IDs
        ipv.integration_parameter_value_id,
        ipv.legal_entity_id,
        ipv.integration_parameter_id,
        ipv.payroll_integration_id,

        -- Strings
        pi.country_code,
        pi.vendor,

        -- Numerics

        -- Booleans
        pi.has_self_serve_mapping,

        -- Dates

        -- Timestamps
        ipv.created_at as rtp_integration_created_at

    from {{ ref('stg_deel_payroll_data_sync_hub__integration_parameter_values') }} as ipv
        inner join {{ ref('stg_deel_payroll_data_sync_hub__integration_parameters') }} as ip
            on ipv.integration_parameter_id = ip.integration_parameter_id
        inner join {{ ref('stg_deel_payroll_data_sync_hub__payroll_integrations') }} as pi
            on ipv.payroll_integration_id = pi.payroll_integration_id
    where
        ip.key = 'real_time_payroll_visibility' -- key for RTP visibility in admin
        and ipv.value = 'true' -- value is a string field with different data values therefore 'true' is a string
)

select *
from final
