-- fact_employee_payroll_taxes.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with payroll_taxes as (
    select
        epe.payroll_event_id,
        e.payroll_legal_entity_id,
        e.contract_oid,
        e2.first_name || ' ' || e2.last_name as employee_name,
        t.name as tax_name,
        t.tax_code,
        t.tax_type,
        pt.tax_amount,
        pt.gross_wages,
        pt.subject_wages_without_limit,
        pt.taxable_wages,
        pt.created_at as tax_created_at,
        pt.updated_at as tax_updated_at,
        null as adjusted_payroll_id
    from {{ ref('stg_deel_employment__payroll_taxes') }} as pt
        inner join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on pt.employment_payroll_event_id = epe.employment_payroll_event_id
        inner join {{ ref('stg_deel_employment__employments') }} as e
            on epe.employment_id = e.employment_id
        inner join {{ ref('stg_deel_employment__employees') }} as e2
            on e.employee_id = e2.employee_id
        left join {{ ref('stg_deel_tax_store__taxes') }} as t
            on pt.tax_id = t.tax_id
),

adjustments as (
    select
        adj.payroll_event_to_make_adjustment_in_id as payroll_event_id,
        e.payroll_legal_entity_id,
        e.contract_oid,
        e2.first_name || ' ' || e2.last_name as employee_name,
        t.name as tax_name,
        t.tax_code,
        t.tax_type,
        pai.tax_amount,
        pai.gross_wages,
        pai.subject_wages_without_limit,
        pai.taxable_wages,
        adj.created_at as tax_created_at,
        adj.updated_at as tax_updated_at,
        adj.payroll_event_to_be_adjusted_id as adjusted_payroll_id
    from {{ ref('stg_deel_employment__payroll_adjustments') }} as adj
        left join {{ ref('stg_deel_employment__payroll_adjustment_items') }} as pai
            on adj.payroll_adjustments_id = pai.payroll_adjustment_id
        inner join {{ ref('stg_deel_employment__employments') }} as e
            on pai.employment_id = e.employment_id
        inner join {{ ref('stg_deel_employment__employees') }} as e2
            on e.employee_id = e2.employee_id
        left join {{ ref('stg_deel_tax_store__taxes') }} as t
            on pai.tax_id = t.tax_id
),

taxes_adj as (
    select * from payroll_taxes
    union
    select * from adjustments
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_oid','tax_created_at','tax_code','adjusted_payroll_id']) }} as unique_key,
        *
    from taxes_adj
)

select * from final
