-- stg_deel_it_public__organization_asset_details

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id,
        item_id,
        organization_id,

        -- Strings
        created_by,
        updated_by,

        -- Numerics
        purchase_value_amount,
        purchase_value_currency,

        -- Timestamps
        cast(purchased_at as timestamp) as purchased_at,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at,

        -- Dates
        end_of_life_on

    from {{ source('deelit_public_stream', 'organization_asset_details') }}
    where
        "_meta/op" != 'd'
        and id != '00000000-0000-0000-0000-000000000000'
    -- Estuary ingestion column to remove soft deletes
    and "_meta/op" != 'd'

)

select *
from final
