-- dim_organization_product_adoption.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['daily', 'core', 'product_usage'],
  )
}}

with adoption_data as (
    select
        organization_id,
        feature_category,
        feature_name,
        reporting_date,
        is_adopted,
        row_number() over (partition by organization_id, feature_category, feature_name order by reporting_date asc) as rn
    from {{ ref('int_organization_product_usage_daily') }}
    where is_adopted = true
),

aggregation as (
    select
        {{ dbt_utils.generate_surrogate_key(['ad.organization_id', 'ad.feature_name']) }} as unique_key,
        ad.organization_id,
        ad.feature_category,
        ad.feature_name,
        dsoo.onboarding_completed_at::date as onboarding_completed_date,
        min(ad.reporting_date) as first_adopted_date
    from adoption_data as ad
        left join {{ ref('dim_signup_and_onboarding_organizations') }} as dsoo
            on ad.organization_id = dsoo.organization_id
    where ad.rn = 1
    group by all
),

final as (
    select
        *,
        datediff(day, onboarding_completed_date, first_adopted_date) as days_to_value
    from aggregation
)

select *
from final
