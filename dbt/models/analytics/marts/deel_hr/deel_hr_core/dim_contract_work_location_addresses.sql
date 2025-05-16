-- dim_contract_work_location_addresses

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (
    select
        -- Primary Key
        contract_work_location_address_id,

        -- IDs
        contract_id,
        organization_id,
        remote_address_id,
        entity_address_id,

        -- Strings
        work_location_address_type,

        -- Numerics

        -- Booleans
        is_active,
        is_original_work_location_address,

        -- Dates
        end_date,
        effective_date,

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('int_contract_work_location_addresses') }}
)

select *
from final
