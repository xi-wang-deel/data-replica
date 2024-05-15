-- fact_g2n_report_item_variances.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        unique_key,
        g2n_report_item_variance_id,
        g2n_report_item_variance_reason_id,
        payroll_report_column_id,
        payroll_event_id,
        g2n_report_item_id,
        last_g2n_report_item_id,
        contract_id,

        -- Strings
        variance_label,
        variance_category,
        variance_subcategory,
        variance_status,
        variance_reason_title,
        variance_reason_default_note,
        is_automated_explanation,
        has_auto_prepopulated_reason,

        -- Numerics
        variance_value,
        last_variance_value,
        variance_difference,
        variance_percentual_difference,
        confidence,

        -- Booleans
        is_variance_reason_active,
        has_custom_note,

        -- Dates

        -- Timestamps
        variance_created_at,
        variance_updated_at,
        variance_explanation_created_at,
        variance_automated_reason_created_at,
        variance_reason_created_at

    from {{ ref('int_g2n_report_items_variance') }}
)

select *
from final
