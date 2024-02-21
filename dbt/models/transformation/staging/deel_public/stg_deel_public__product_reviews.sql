-- stg_deel_public__product_reviews.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as review_id,
        product,
        data as additional_info,
        profileid as profile_id,
        rating,
        action,
        category,
        message,
        message_category,
        team_name,
        product_vertical,
        open_replay_session_id,
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'productreviews') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
