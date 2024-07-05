-- stg_deel_public__g2n_report_items.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as g2n_report_item_id,
        g2n_report_id::string as g2n_report_id,
        contract_id::string as contract_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _fivetran_synced::timestamp_ntz as fivetran_synced_at,

        -- Semi-structured data
        data

    from {{ source('deel_public', 'g2n_report_items') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
