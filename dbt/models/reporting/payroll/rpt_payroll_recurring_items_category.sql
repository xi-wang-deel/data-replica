-- rpt_payroll_recurring_items_category.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['hourly'],
) }}

with emp_recurring_items_category as (
    select
        items.employee_recurring_item_id,
        items.employment_id,
        items.amount,
        items.start_date,
        items.end_date,
        prc.payroll_report_column_id,
        prc.payroll_legal_entity_id,
        prc.category,
        prc.sub_category,
        prc.label
    from {{ ref('stg_deel_employment__employee_recurring_items') }} as items
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on items.payroll_report_column_id = prc.payroll_report_column_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['e.payroll_event_id','items.payroll_legal_entity_id','items.payroll_report_column_id']) }}
            as unique_key,
        e.payroll_event_id,
        -- Strings
        items.category as payroll_item_category,
        items.sub_category as payroll_item_sub_category,
        items.label as payroll_item_label,
        -- Numerics
        count(items.employee_recurring_item_id) as active_employee_recurring_items,
        sum(items.amount) as amount_recurring_items
    from
        {{ ref('fact_employee_payroll_cycles') }} as e
        left join emp_recurring_items_category as items
            on
                e.employment_id = items.employment_id
                and e.cycle_start_date between items.start_date and coalesce(items.end_date, current_date)
    where
        items.employment_id is not null
    group by all
)

select *
from final
