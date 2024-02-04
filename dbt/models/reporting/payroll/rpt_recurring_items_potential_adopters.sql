-- rpt_recurring_items_potential_adopters.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'payroll',
        unique_key = 'unique_key',
        tags = ['hourly']
    )
}}
/*
Check actual G2N items in the Recurring items feature with frequency = 'EVERY_CYCLE'
exclude items with frequency LAST_CYCLE_ONLY and FIRST_CYCLE_ONLY
*/

with emp_recurring_items_feature as (
    select distinct
        e.payroll_legal_entity_id,
        items.employee_recurring_item_id,
        items.employment_id,
        items.frequency,
        items.amount,
        items.start_date,
        items.end_date,
        prc.payroll_report_column_id,
        prc.category,
        prc.sub_category,
        prc.label
    from {{ ref('stg_deel_employment__employee_recurring_items') }} as items
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on items.payroll_report_column_id = prc.payroll_report_column_id
        left join {{ ref('fact_employee_payroll_cycles') }} as e
            on items.employment_id = e.employment_id
    where
        items.frequency = 'EVERY_CYCLE'
),

---Get entities with all G2N items/payroll_items per cycle in 2024
entity_emp_payroll_items as (
    select distinct
        --entity
        e.payroll_legal_entity_id,
        entity.legal_entity_name,

        --payroll cycle
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,

        --employment
        e.employment_id,

        --payroll item
        epri.payroll_report_column_id,
        prc.type as payroll_item_type,
        prc.category as payroll_item_category,
        prc.sub_category as payroll_item_sub_category,
        prc.label as payroll_item_name

    from {{ ref('fact_employee_payroll_cycles') }} as e
        left join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on
                e.payroll_event_id = epe.payroll_event_id
                and e.employment_id = epe.employment_id
        left join {{ ref('stg_deel_employment__payroll_report_items') }} as epri
            on epe.employment_payroll_event_id = epri.employment_payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_report_columns') }} as prc
            on epri.payroll_report_column_id = prc.payroll_report_column_id
        left join {{ ref('dim_legal_entity') }} as entity
            on e.payroll_legal_entity_id = entity.legal_entity_id
    where
        prc.type = 'PAYROLL'
        and e.cycle_start_date >= '2024-01-01'
),

/*
Potential Adopters of Recurring items feature:
Check entities with:
1. payroll items in recurring items feature where frequency = 'EVERY_CYCLE'
2. but not using the Recurring items feature
*/
final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['api.payroll_legal_entity_id','api.payroll_report_column_id', 'api.payroll_event_id']) }} as unique_key,
        api.payroll_legal_entity_id,
        api.payroll_event_id,
        api.payroll_report_column_id,
        -- Strings
        api.legal_entity_name,
        api.payroll_item_type,
        api.payroll_item_category,
        api.payroll_item_sub_category,
        api.payroll_item_name,
        --date
        api.cycle_start_date,
        api.cycle_end_date,
        -- Numerics
        count(distinct api.employment_id) as count_employments
    from entity_emp_payroll_items as api
        left join emp_recurring_items_feature as ri
            on api.payroll_report_column_id = ri.payroll_report_column_id
    where
        ri.payroll_report_column_id is not null
        -- removing entity already using recurring items feature
        and api.payroll_legal_entity_id in (
            select payroll_legal_entity_id
            from emp_recurring_items_feature
        )
    group by all
)

select *
from final
