-- stg_deel_verifications__background_check_packages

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
        id as package_id,

        -- Strings
        name,
        provider,

        -- Numerics
        custom_price::number as custom_price,

        -- Timestamps
        created_at::timestamptz as created_at,
        updated_at::timestamptz as updated_at

    from {{ source('deel_verifications_stream', 'background_check_packages') }}
    where "_meta/op" != 'd'
)

select *
from final
