-- stg_google_play__reviews.sql

{{
  config(
    materialized = 'view',
    schema = 'google_play',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['_line', 'review_submit_date_and_time']) }} as review_id,
        reviewer_language,
        review_text,
        review_link,
        app_version_name,
        star_rating,
        review_last_update_date_and_time as last_modified_at
    from {{ source('google_play', 'reviews') }}
)

select *
from final
