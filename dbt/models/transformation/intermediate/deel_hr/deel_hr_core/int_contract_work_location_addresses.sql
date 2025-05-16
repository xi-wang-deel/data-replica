-- int_contract_work_location_addresses.sql

{{ config(
    materialized = 'table',
    unique_key = 'contract_work_location_address_id',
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
        iff(
            row_number() over (partition by contract_id order by created_at,effective_date)=1,true,false) as is_original_work_location_address,

        -- Dates
        end_date,
        effective_date,

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_public__contract_work_location_addresses') }}
)

select *
from final
