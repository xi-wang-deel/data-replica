-- stg_deel_public__admin_product_reviews.sql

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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        data

    from {{ source('deel_public', 'admin_product_reviews') }}
    where
        _fivetran_deleted = false
)

select *
from final
