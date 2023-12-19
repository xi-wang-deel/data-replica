-- int_organization_csat_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

ratings as ( -- import rating records and count by profile_id and day
    select
        coalesce(p.last_organization_id::text, 'no_organization_attributed') as organization_id,
        csat.profile_id,
        csat.created_at::date as date,
        'n/a' as business_unit,
        count(distinct csat.review_id) as reviews,
        count_if(csat.rating = 'good') as good_reviews,
        count_if(csat.rating = 'bad') as bad_reviews,
        count_if(csat.rating = 'neutral') as neutral_reviews,
        object_construct(
            'review_id', csat.review_id,
            'profile_id', csat.profile_id,
            'created_at', csat.created_at,
            'rating', csat.rating,
            'category', csat.category
        ) as rating_details
    from
        {{ ref('stg_deel_public__product_reviews') }} as csat
        left join {{ ref('stg_deel_public__profile') }} as p
            on csat.profile_id = p.profile_id
    group by all
),

final as ( -- aggregate by day and organization
    select
        {{ dbt_utils.generate_surrogate_key(['d.date' , 'r.organization_id', 'r.business_unit']) }} as unique_key,
        d.date,
        r.organization_id,
        r.business_unit,
        sum(r.reviews) as reviews_submitted,
        sum(r.good_reviews) as good_reviews_submitted,
        sum(r.bad_reviews) as bad_reviews_submitted,
        sum(r.neutral_reviews) as neutral_reviews_submitted,
        object_agg(uuid_string(), r.rating_details) as daily_rating_details
    from date_base as d
        left join ratings as r
            on d.date = r.date
            -- join on review submitted date
    group by 1, 2, 3, 4
)

select *
from final
