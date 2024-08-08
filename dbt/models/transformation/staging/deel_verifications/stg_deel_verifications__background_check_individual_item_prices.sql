-- stg_deel_verifications__background_check_individual_item_prices.sql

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
        price,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_verifications', 'background_check_individual_item_prices') }}
    where _fivetran_deleted = false
)

select *
from final
