-- int_organization_product_features_usage_monthly.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core', 'product_data_hub']
  )
}}

with final as (
    select
        unique_key,
        date_trunc(month, reporting_date) as reporting_month,
        organization_id,
        feature_category,
        feature_name,
        input_metric_1_name,
        input_metric_2_name,
        output_metric_name,
        input_metric_1,
        input_metric_2,
        output_metric,
        adoption_status,
        is_adopted
    from {{ ref('int_organization_product_features_usage_daily') }}

    -- see int_organization_product_features_usage_monthly__reporting_month for more details
    where iff(
        date_trunc(month, reporting_date) = date_trunc(month, current_date),
        iff(reporting_date = (
            select max(reporting_date) as most_recent_reporting_date
            from {{ ref('int_organization_product_features_usage_daily') }}
        ),
        true, false),
        iff(reporting_date = last_day(reporting_date, month), true, false)
    )
)

select *
from final
