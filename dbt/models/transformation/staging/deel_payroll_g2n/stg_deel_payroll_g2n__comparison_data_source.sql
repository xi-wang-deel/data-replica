-- stg_deel_payroll_g2n__comparison_data_source.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'comparison_data_source_id',
    tags = ['hourly']
) }}

with final as (
    select

        -- IDs
        id as comparison_data_source_id,
        comparison_data_group_id,
        metadata:eventId::string as payroll_event_id,

        -- Strings
        type as comparison_type,

        -- Numerics

        -- Booleans

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        metadata

    from {{ source('deel_payroll_g2n', 'comparison_data_source') }}
    where _fivetran_deleted = false
)

select *
from final
