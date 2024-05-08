-- dim_payroll_report_template_rows

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payroll_report_item_template_row_id',
    tags = ['hourly']
) }}

with template_rows as (
    select *
    from {{ ref('int_payroll_report_template_rows') }}
),

final as (
    select
        -- IDs
        payroll_report_item_template_row_id,
        payroll_report_column_id,
        payroll_report_item_template_id,
        payroll_legal_entity_id,
        organization_id,

        -- Strings
        template_name,
        number_separator,
        header_position,
        column_name,
        legal_entity_name,
        organization_name,

        -- Numerics
        header_rows,

        -- Booleans
        should_not_map,
        is_templated_deleted,
        is_template_row_deleted,

        -- Dates

        -- Timestamps
        template_created_at,
        template_row_created_at,
        template_deleted_at

    from template_rows
)

select *
from final
