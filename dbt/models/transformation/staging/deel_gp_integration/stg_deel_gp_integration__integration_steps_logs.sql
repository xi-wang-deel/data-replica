-- stg_deel_gp_integration__integration_steps_logs.sql

{{ config(
    materialized = 'view',
    schema = 'deel_gp_integration',
    unique_key = 'integration_steps_logs_id',
    tags = ['hourly']
) }}


with final as (
    select

        -- IDs
        id as integration_steps_logs_id,
        entity_id,
        case when entity_name = 'CONTRACT' then entity_id end as contract_oid,

        -- Strings
        lower(integration_name) as integration_name,
        lower(entity_name) as entity_name,
        lower(response) as response,
        lower(step) as integration_step,
        lower(status) as integration_status,
        message,

        -- Numerics

        -- Booleans

        -- Timestamps
        timestamp as integration_at,
        checked_at

        -- Semi-structured data

    from {{ source('deel_gp_integration', 'integration_steps_logs') }}
    where _fivetran_deleted = false
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
)

select *
from final
