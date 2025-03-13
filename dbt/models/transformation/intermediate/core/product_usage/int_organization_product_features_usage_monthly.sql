-- int_organization_product_features_usage_monthly.sql

-- depends_on: {{ ref('stg_dbt_artifacts__model_executions') }}

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    cluster_by = 'reporting_month',
    transient = false,
    )
}}

with incremental_cte as (
    select *
    from {{ ref('int_organization_product_features_usage_daily') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (
            select max(dbt_run_completed_at) as last_run_completed_at
            from {{ ref('stg_dbt_artifacts__model_executions') }}
            where
                node_id = 'model.snowflake.int_organization_product_features_usage_monthly'
                and status = 'success' and dbt_run_completed_at is not null
            ) --noqa
    {% endif %} --noqa
),

final as (
    select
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
    from incremental_cte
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

select
    {{ dbt_utils.generate_surrogate_key(
            ['reporting_month', 'organization_id', 'feature_category', 'feature_name']) }} as unique_key,
    *
from final
