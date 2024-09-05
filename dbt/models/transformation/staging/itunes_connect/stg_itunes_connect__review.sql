-- stg_itunes_connect__review.sql

{{
  config(
    materialized = 'view',
    schema = 'itunes_connect',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as review_id,
        title,
        content as review,
        country_code,
        app_version_string,
        rating,
        total_views,
        helpful_views,
        edited,
        is_editable,
        is_required,
        last_modified as last_modified_at
    from {{ source('itunes_connect', 'review') }}
)

select *
from final
