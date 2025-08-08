-- fact_worker_contract_daily_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    cluster_by=['year', 'month', 'organization_id'],
    enabled = False
    )
}}

with date_spine as (
    select date
    from {{ ref('date_reference') }}
),

-- Select all benefits that have ever been enrolled. Use the keys specified to distinguish unique enrollments
-- (e.g. if a contract enrolls, unenrolls, and then re-enrolls, count these as two separate enrollments)
historical_benefit_enrollments as (

    select distinct
        {{ dbt_utils.generate_surrogate_key([
            'b.contract_id',
            'b.benefit_id',
            'b.selected_benefit_provider_id',
            'b.selected_benefit_provider_plan_id',
            "case when b.contract_type = 'EOR' then o.offered_at::string else b.offered_through_oe_id::string end"]) }} as enrollment_id
    from {{ ref('deel_public__ba_contract_benefits_snapshot') }} as b
        left join {{ ref('stg_deel_benefits__contract_benefit_offerings') }} as o
            on b.id = o.ba_contract_benefit_id
    where
        b.status = 'ENROLLED'
        and b._fivetran_deleted = false
        and b.effective_from < current_date
        and b.asserted_from < current_date
        and coalesce(b.asserted_to, current_date) >= current_date

),

-- Obtain the start and end dates of unique enrollments.
benefit_details as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'b.contract_id',
            'b.benefit_id',
            'b.selected_benefit_provider_id',
            'b.selected_benefit_provider_plan_id',
            "case when b.contract_type = 'EOR' then o.offered_at::string else b.offered_through_oe_id::string end"]) }} as enrollment_id,
        b.contract_id,
        greatest_ignore_nulls(o.offered_at, c.start_date) as start_at,
        least_ignore_nulls(o.ended_at, c.end_date, b.ended_at, b.deleted_at, b.effective_to) as end_at
    from {{ ref('stg_deel_benefits__contract_benefits') }} as b
        left join {{ ref('stg_deel_benefits__contract_benefit_offerings') }} as o
            on b.ba_contract_benefit_id = o.ba_contract_benefit_id
        inner join {{ ref('ddd_int_workers') }} as c
            on b.contract_id = c.contract_id
    -- Since effective_to is being used to determine end_date, order by effective_to first before effective_from
    qualify row_number() over (partition by enrollment_id order by b.effective_to desc nulls first, b.effective_from desc) = 1

),

-- Filter for only those benefits that have been enrolled historically
-- i.e. remove those that ended while awaiting enrollment, or before the contract started, etc etc.
benefits as (
    select bd.*
    from benefit_details as bd
        inner join historical_benefit_enrollments as hbe
            on bd.enrollment_id = hbe.enrollment_id
),

equity as ( -- need to consider behavior where grant status and grant date is null
    select
        deel_people_id,
        grant_date,
        true as was_granted_equity_on_date
    from {{ source('ddd_equity', 'dim_equity_source') }}
    where
        grant_status = 'GRANTED'
        and grant_date is not null
),

immigration_cases as (
    select
        contract_id,
        created_date,
        expected_completion_date,
        true as has_active_immigration_case_on_date
    from {{ source('ddd_immigration', 'dim_immigration_cases_source') }}
),

immigration_docs as (
    select
        contract_id,
        created_date,
        expiration_date,
        true as has_valid_immigration_document_on_date
    from {{ source('ddd_immigration', 'dim_immigration_wallets_source') }}
),

employment_terms as ( -- Need to fix an issue with the underlying SCD model
    select
        contract_oid,
        job_title,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        compensation_rate_usd,
        effective_from,
        effective_to
    from {{ ref('ddd_int_employment_terms_scd') }}
),

invoice_metrics as (
    select
        contract_id,
        issued_date,
        sum(line_item_total_usd) as total_invoiced_usd

    from {{ ref('report_invoice_ledger_source') }}
    where
        contract_id is not null
    group by all
),

payslip_metrics as (
    select
        contract_id,
        pay_date,
        round(sum(net_pay_usd), 2) as net_pay_usd,
        round(sum(gross_pay_usd), 2) as gross_pay_usd,
        round(sum(base_salary_usd), 2) as base_salary_usd,
        round(sum(employer_cost_usd), 2) as employer_cost_usd,
        round(sum(employer_contribution_usd), 2) as employer_contribution_usd,
        round(sum(employer_other_liabilities_usd), 2) as employer_other_liabilities_usd

    from {{ ref('fact_worker_payslips_source') }}
    where contract_id is not null and pay_date is not null
    group by all
),

final as (

    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['d.date', 'c.contract_oid']) }} as unique_key,
        d.date,
        date_trunc(month, d.date) as month,
        date_trunc(year, d.date) as year,
        c.contract_oid as contract_id,

        -- Foreign Keys
        c.deel_people_id,
        c.organization_uuid as organization_id,
        c.legal_entity_id,
        c.group_id,

        -- SCDs
        --         worker_status
        --         contract_status
        employment_terms.job_title,
        employment_terms.compensation_currency,
        employment_terms.compensation_scale,
        employment_terms.compensation_rate,
        employment_terms.compensation_rate_usd,

        -- Booleans
        d.date >= c.on_deel_at::date as is_on_deel,
        d.date = c.first_work_date::date as is_first_work_date,
        coalesce(d.date = c.expected_end_date::date, false) as is_expected_end_date,
        coalesce(d.date = c.actual_end_date::date, false) as is_actual_end_date,
        coalesce(d.date = c.end_date::date, false) as is_end_date,
        coalesce(max(equity.was_granted_equity_on_date is not null), false) as was_granted_equity_on_date,
        coalesce(max(immigration_cases.has_active_immigration_case_on_date is not null), false) as has_active_immigration_case_on_date,
        coalesce(max(immigration_docs.has_valid_immigration_document_on_date is not null), false) as has_valid_immigration_document_on_date,

        -- Invoice Metrics
        --         invoice_metrics.deel_fees_invoiced_usd,
        --         invoice_metrics.employer_cost_invoiced_usd,
        --         invoice_metrics.salary_invoiced_usd,
        --         invoice_metrics.other_invoiced_usd,
        coalesce(invoice_metrics.total_invoiced_usd, payslip_metrics.gross_pay_usd) as gross_worker_pay_usd,

        -- Time Off Metrics
        --         time_off_metrics.current_time_off_balance,
        --         time_off_metrics.time_off_requested,

        -- Time Tracking Metrics
        --         time_tracking_metrics.shift_total_hours,
        --         time_tracking_metrics.shift_total_break_hours,
        --         time_tracking_metrics.shift_worked_hours,

        max(benefits.contract_id is not null) as has_active_benefit


    from date_spine as d
        inner join {{ ref('ddd_int_worker_contracts') }} as c
            on d.date between c.first_work_date::date and coalesce(c.end_date, current_date)::date
        left join equity
            on
                c.deel_people_id = equity.deel_people_id
                and d.date = equity.grant_date
        left join immigration_cases
            on
                c.contract_oid = immigration_cases.contract_id
                and d.date between immigration_cases.created_date and immigration_cases.expected_completion_date
        left join immigration_docs
            on
                c.contract_oid = immigration_docs.contract_id
                and d.date between immigration_docs.created_date and coalesce(immigration_docs.expiration_date, current_date)
        left join employment_terms
            on
                c.contract_oid = employment_terms.contract_oid
                and d.date between employment_terms.effective_from and employment_terms.effective_to
        left join invoice_metrics
            on
                c.contract_oid = invoice_metrics.contract_id
                and d.date = invoice_metrics.issued_date
        left join payslip_metrics
            on
                c.contract_oid = payslip_metrics.contract_id
                and d.date = payslip_metrics.pay_date
        left join benefits
            on
                c.contract_id = benefits.contract_id
                and d.date between benefits.start_at and coalesce(benefits.end_at, current_date)
    where c.organization_id is not null
    group by all

)

select *
from final
