-- fact_worker_payslips_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_payroll',
    tags = ['ddd', 'ddd_source'],
    )
}}

with payslips_source as (
    select
        payslips.* exclude (global_payroll_contract_id, peo_contract_id, hris_contract_id, from_date, to_date),
        contracts.contract_id,
        contracts.contract_oid,
        contracts.deel_people_id,
        teams.organization_id,
        contracts.contract_type,
        contracts.contract_category
    from {{ ref('stg_deel_public__payslips') }} as payslips
        left join {{ ref('stg_deel_public__eor_contracts') }} as eorc
            on payslips.eor_contract_id = eorc.eor_contract_id
        left join {{ ref('ddd_int_worker_contracts') }} as contracts
            on
                coalesce(eorc.contract_id, payslips.global_payroll_contract_id, payslips.peo_contract_id, payslips.hris_contract_id)
                = contracts.contract_id
        left join {{ ref('stg_deel_public__teams') }} as teams
            on contracts.team_id = teams.team_id
    where payslips.payslip_deleted_at is null
),

g2n as (
    select
        g2n_report_id,
        payroll_event_external_id
    from {{ ref('stg_deel_public__g2n_report') }}
    qualify row_number() over (partition by g2n_report_id order by g2n_created_at desc) = 1
),

g2n_amount as (
    select
        items.contract_id,
        g2n.payroll_event_external_id,
        sum(items.net_pay) as net_pay,
        sum(items.gross_pay) as gross_pay,
        sum(items.base_salary) as base_salary,
        sum(items.employer_cost) as employer_cost,
        sum(items.employer_contribution) as employer_contribution,
        sum(items.employer_other_liabilities) as employer_other_liabilities
    from {{ ref('ddd_int_g2n_report_items_flattened') }} as items
        left join g2n
            on items.g2n_report_id = g2n.g2n_report_id
    group by 1, 2
),

payroll_events as (
    select
        payroll_event_id,
        payroll_calendar_id,
        cycle_start_date,
        cycle_end_date,
        payroll_event_type
    from {{ ref('stg_deel_employment__payroll_events') }}
),

organizations as (
    select
        organization_id,
        organization_uuid
    from {{ ref('stg_deel_public__organizations') }}
),

final as (
    select
        -- IDs
        payslips.payslip_id,
        payslips.contract_oid as contract_id,
        payslips.deel_people_id,
        orgs.organization_uuid as organization_id,

        -- Strings
        payslips.contract_type,
        payslips.contract_category,
        payslips.payslip_status,

        -- Numerics
        g2n_amount.net_pay,
        g2n_amount.gross_pay,
        g2n_amount.base_salary,
        g2n_amount.employer_cost,
        g2n_amount.employer_contribution,
        g2n_amount.employer_other_liabilities,

        -- Dates
        payroll_events.cycle_start_date,
        payroll_events.cycle_end_date,

        -- Timestamps
        payslips.payslip_created_at,
        payslips.payslip_rejected_at,
        payslips.payslip_uploaded_at,
        payslips.payslip_published_at,
        payslips.payslip_updated_at

    from payslips_source as payslips
        left join g2n_amount
            -- 1 G2N record per contract per cycle for 1 payslip
            on
                payslips.contract_id = g2n_amount.contract_id
                and payslips.payroll_event_external_id = g2n_amount.payroll_event_external_id
        left join payroll_events
            -- N payslip for 1 payroll cycle
            on payslips.payroll_event_external_id = payroll_events.payroll_event_id
        left join organizations as orgs
            on payslips.organization_id = orgs.organization_id
    where
        payslips.contract_category is not null
        and payslips.contract_category != 'eor'

)

select *
from final
