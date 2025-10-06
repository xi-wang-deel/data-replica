-- fact_payroll_report_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_report_item_id',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payroll_report_item_id,
        payroll_report_column_id,
        employment_payroll_event_id,
        last_change_by,

        -- Strings
        value,
        ytd_value,
        qtd_value,
        source,
        source_name,
        entry_method,

        -- Booleans
        is_overwritten,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_employment__payroll_report_items') }}
)

select *
from final
