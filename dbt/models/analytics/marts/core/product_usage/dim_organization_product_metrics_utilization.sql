-- dim_organization_product_metrics_utilization.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['core', 'product_data_hub']
  )
}}

with adoption_data_per_feature as (
    select
        feature_name,
        metric_category,
        min(reporting_date) as feature_created_date
    from {{ ref('int_pdh_unified') }}
    where
        output_metric > 0
        or is_adopted = true
    group by all
),

adoption_data_per_org as (
    select
        organization_id,
        feature_category,
        feature_name,
        metric_category,
        is_adopted,
        min(reporting_date) as first_adopted_date
    from {{ ref('int_pdh_unified') }}
    where is_adopted = true
    group by all
),

aggregation as (
    select
        {{ dbt_utils.generate_surrogate_key(['adpo.organization_id', 'adpo.feature_name', 'adpo.metric_category']) }} as unique_key,
        adpo.organization_id,
        adpo.feature_category,
        adpo.feature_name,
        adpo.metric_category,
        bo.platform_created_at::date as platform_created_date,
        adpf.feature_created_date,
        adpo.first_adopted_date
    from adoption_data_per_org as adpo
        left join adoption_data_per_feature as adpf
            on 
                adpo.feature_name = adpf.feature_name
                and adpo.metric_category = adpf.metric_category
        left join {{ ref('base_organization') }} as bo
            on adpo.organization_id = bo.organization_id
    group by all
),

final as (
    select
        *,
        datediff(day, iff(platform_created_date > feature_created_date, platform_created_date, feature_created_date), first_adopted_date) as days_to_value, -- take moment when org was created when feature was created earlier
        iff(days_to_value >= 0, days_to_value, null) as days_to_value_clean
    from aggregation
)

select
    unique_key,
    organization_id,
    feature_category,
    feature_name,
    metric_category,
    platform_created_date,
    feature_created_date,
    first_adopted_date,
    days_to_value_clean as days_to_value

from final
