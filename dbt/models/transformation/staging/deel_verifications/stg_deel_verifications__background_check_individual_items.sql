-- stg_deel_verifications__background_check_individual_items

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as check_individual_item_id,
        public_id,

        -- Strings
        name,
        third_party_name,
        provider,

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_individual_items') }}
    where "_meta/op" != 'd'
)

select *
from final
