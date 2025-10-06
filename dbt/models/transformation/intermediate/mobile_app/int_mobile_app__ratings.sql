-- int_mobile_app__ratings

{{
  config(
    materialized = 'table',
    schema = 'mobile_app',
    tags = ['hourly']
  )
}}

with app_unions as (
    select
        last_modified_at,
        'app_store' as store,
        review_id::varchar as review_id,
        rating,
        review
    from
        {{ ref('stg_itunes_connect__review') }}

    union all

    select
        last_modified_at,
        'google_play' as store,
        review_id::varchar,
        star_rating,
        review_text
    from
        {{ ref('stg_google_play__reviews') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['store', 'review_id']) }} as unique_key,
        review_id,
        rating,
        review,
        store,
        last_modified_at
    from
        app_unions
)

select *
from final
