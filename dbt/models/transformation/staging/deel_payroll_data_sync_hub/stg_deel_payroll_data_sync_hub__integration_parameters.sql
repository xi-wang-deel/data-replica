-- stg_deel_payroll_data_sync_hub__integration_parameters.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'integration_parameter_id',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        id as integration_parameter_id,
        payroll_integration_id::string as payroll_integration_id,

        -- Strings
        key,
        name,
        description,
        field_type::string as field_type,
        default_value,
        integration_type::string as integration_type,

        -- Numerics
        -- Booleans
        required as is_required,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'integration_parameters') }}
    where "_meta/op" != 'd'
)

select *
from final
