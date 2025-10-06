-- stg_deel_public__whitelabel_feature_names.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as feature_id,

        -- Strings
        feature_name,
        product_name,

        -- Booleans
        hidden as is_hidden,

        -- Timestamps
        updated_at::timestamp_tz as feature_updated_at

    from {{ source('deel_public_stream', 'white_label_feature_names') }}
    where "_meta/op" != 'd'

)

select *
from final
