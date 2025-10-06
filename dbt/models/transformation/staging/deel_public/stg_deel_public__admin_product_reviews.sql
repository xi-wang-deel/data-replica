-- stg_deel_public__admin_product_reviews

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'admin_product_review_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as admin_product_review_id,
        user_id,
        -- Strings
        product,
        category,
        action,
        message,
        team_name,
        rating,
        message_category,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(data) as data,

    from {{ source('deel_public_stream', 'admin_product_reviews') }}
    where
        "_meta/op" != 'd'
)

select *
from final
