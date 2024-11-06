-- int_g2n_items_grouped_by_contracts.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with g2n_item_source as (
    select *
    from {{ ref('int_g2n_report_items_flattened') }}
),

grouping_g2n_item as (
    select
        contract_id,
        g2n_report_id,
        contract_oid,
        max(base_salary) as base_salary,
        sum(gross_pay) as gross_pay,
        sum(net_pay) as net_pay,
        sum(employer_cost) as employer_cost,
        sum(employer_contribution) as employer_contribution,
        sum(employer_other_liabilities) as employer_other_liabilities,
        sum(funding_amount) as funding_amount,
        sum(eor_ops_severance_payout) as eor_ops_severance_payout,
        sum(total_severance_pay) as total_severance_pay,
        sum(eor_ops_vacation_accrual_payout) as eor_ops_vacation_accrual_payout,
        sum(not_paid_through_deel) as not_paid_through_deel,
        sum(paid_through_deel) as paid_through_deel,
        max(created_at) as created_at,
        max(updated_at) as updated_at
    from g2n_item_source
    group by contract_id, g2n_report_id, contract_oid
),

int_employment_term as (
    select
        contract_id,
        name as employee_name,
        compensation_currency
    from {{ ref('int_employment_terms') }}
    where is_active_employment_term
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['item.contract_oid', 'item.g2n_report_id']) }} as unique_key,
        item.contract_id,
        item.contract_oid,
        item.g2n_report_id,
        g2n.payroll_event_external_id,
        pe.payroll_legal_entity_id,
        pe.organization_id,

        -- Strings
        term.employee_name,
        term.compensation_currency,
        pe.payroll_legal_entity_name,
        pe.payroll_legal_entity_country_code,
        pe.payroll_event_type,
        pe.experience_type,

        -- Numerics
        item.base_salary,
        item.gross_pay,
        item.net_pay,
        item.employer_cost,
        item.employer_contribution,
        item.employer_other_liabilities,
        item.funding_amount,
        item.eor_ops_severance_payout,
        item.total_severance_pay,
        item.eor_ops_vacation_accrual_payout,
        item.not_paid_through_deel,
        item.paid_through_deel,

        -- Dates
        pe.cycle_start_date,
        pe.cycle_end_date,

        -- Timestamps
        item.created_at,
        item.updated_at

    from grouping_g2n_item as item
        inner join {{ ref('int_g2n_reports') }} as g2n
            on item.g2n_report_id = g2n.g2n_report_id
        left join int_employment_term as term
            on item.contract_id = term.contract_id
        left join {{ ref('int_payroll_events') }} as pe
            on g2n.payroll_event_external_id = pe.payroll_event_id
    where g2n.order_g2n_per_payroll_cycle = 1
)

select *
from final
