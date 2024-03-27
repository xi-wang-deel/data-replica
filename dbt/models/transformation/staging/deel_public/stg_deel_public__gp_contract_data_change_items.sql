-- stg_deel_public__gp_contract_data_change_items.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as gp_contract_data_change_items_id,
        gp_contract_data_changes_id,

        -- Strings
        name,
        value,
        value_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at

        -- Semi-structured data

    from {{ source('deel_public', 'gp_contract_data_change_items') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
