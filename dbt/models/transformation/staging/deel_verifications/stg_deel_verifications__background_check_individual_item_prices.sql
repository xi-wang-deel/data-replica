-- stg_deel_verifications__background_check_individual_item_prices

{{
  config(
    materialized = 'view',
    schema = 'deel_verifications',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['check_item_id',
                                             'country_code']) }} as unique_key,
        -- Ids
        check_item_id as check_individual_item_id,

        -- Strings
        country_code,

        -- Numerics
        price::number as price,

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_individual_item_prices') }}
    where "_meta/op" != 'd'
)

select *
from final
