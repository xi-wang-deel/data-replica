-- int_organization_csat_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with ratings as ( -- import rating records and count by profile_id and day
    select
        coalesce(p.last_organization_id::text, 'no_organization_attributed') as organization_id,
        csat.profile_id,
        csat.created_at::date as reporting_date,
        coalesce(bucm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bucm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        count(distinct csat.review_id) as csat_reviews_submitted,
        count_if(csat.rating = 'good') as csat_reviews_submitted_good,
        count_if(csat.rating = 'bad') as csat_reviews_submitted_bad,
        count_if(csat.rating = 'neutral') as csat_reviews_submitted_neutral,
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
        left join {{ ref('business_unit_csat_mapping') }} as bucm
            on csat.product_vertical = bucm.product_vertical
    group by all
),

final as ( -- aggregate by day and organization
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date' , 'organization_id', 'business_unit', 'primary_product_code']) }} as unique_key,
        reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        sum(csat_reviews_submitted) as csat_reviews_submitted,
        sum(csat_reviews_submitted_good) as csat_reviews_submitted_good,
        sum(csat_reviews_submitted_bad) as csat_reviews_submitted_bad,
        sum(csat_reviews_submitted_neutral) as csat_reviews_submitted_neutral,
        object_agg(uuid_string(), rating_details) as daily_rating_details
    from ratings
    group by all
)

select *
from final
