-- stg_deel_payroll_data_sync_hub__integration_parameter_values.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'integration_parameter_value_id',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        id as integration_parameter_value_id,
        legal_entity_id::string as legal_entity_id,
        integration_parameter_id::string as integration_parameter_id,
        payroll_integration_id::string as payroll_integration_id,

        -- Strings
        value,
        updated_by::string as updater_user_id,

        -- Numerics
        -- Booleans
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'integration_parameter_values') }}
    where "_meta/op" != 'd'
)

select *
from final
