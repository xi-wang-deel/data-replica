-- int_payroll_report_template_rows.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payroll_report_item_template_row_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with template_rows as (
    select
        payroll_report_item_template_row_id,
        payroll_report_column_id,
        payroll_report_item_template_id,
        column_name,
        should_not_map,
        is_template_row_deleted,
        template_row_created_at
    from {{ ref('stg_deel_employment__payroll_report_item_template_rows') }}
),

template as (
    select
        payroll_report_item_template_id,
        payroll_legal_entity_id,
        template_name,
        number_separator,
        header_position,
        header_rows,
        is_templated_deleted,
        template_created_at
    from {{ ref('stg_deel_employment__payroll_report_item_templates') }}
),

final as (
    select
        -- IDs
        tr.payroll_report_item_template_row_id,
        tr.payroll_report_column_id,
        tr.payroll_report_item_template_id,
        t.payroll_legal_entity_id,

        -- Strings
        t.template_name,
        t.number_separator,
        t.header_position,
        tr.column_name,

        -- Numerics
        t.header_rows,

        -- Booleans
        tr.should_not_map,
        t.is_templated_deleted,
        tr.is_template_row_deleted,

        -- Dates

        -- Timestamps
        t.template_created_at,
        tr.template_row_created_at

    from template_rows as tr
        left join template as t
            on tr.payroll_report_item_template_id = t.payroll_report_item_template_id
)

select *
from final
