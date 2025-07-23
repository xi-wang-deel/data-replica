-- int_monthly_employee_benefits_healthcare

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with stg_monthly_employee_benefits_healthcare as ( /*date spine, all accounts for EOM*/
    select
        contract_oid,
        employee_name,
        health_insurance_provider_name,
        health_insurance_plan_name,
        country_prefix,
        country,
        coalesce(number_of_dependents_on_plan, 0) as number_of_dependents_on_plan,
        case
            when number_of_dependents_on_plan > 0 then 1
            else 0
        end as number_of_adult_dependents_on_plan,
        case
            when number_of_dependents_on_plan > 1 then number_of_dependents_on_plan - number_of_adult_dependents_on_plan
            else 0
        end as number_of_child_dependents_on_plan,
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
        allianz_total_cost_usd,
        count(*) - 1 as number_of_duplicate_records,
        reported_month,
        fivetran_synced_at
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    group by all
),

int_finance_contracts as (
    select distinct
        contract_id,
        contract_oid
    from {{ ref('int_finance_contracts') }}
),

netsuite_currency as (
    select
        dc.alpha_2 as mapping_country_code,
        cr.exchange_rate,
        cr.effective_date,
        date_trunc(month, cr.effective_date) as month

    from {{ ref('stg_netsuite_deel__currency_rate') }} as cr
        left join {{ ref('stg_netsuite_deel__currencies') }} as c1
            on cr.transaction_currency_id = c1.currency_id
        left join {{ ref('stg_netsuite_deel__currencies') }} as c2
            on cr.base_currency_id = c2.currency_id
        left join {{ ref('stg_seeds_countries') }} as dc
            on c1.symbol = dc.currency_code
    where
        c2.symbol in ('USD')
        and cr.effective_date = last_day(cr.effective_date)
),

deel_invoice as (
    select
        f.contract_id,
        date_trunc(month, c.issued_at) as month,
        sum(f.total) as invoice_health_allowance_plan_cost,
        sum(f.total * 0.05) as invoice_health_allowance_markup
    from {{ ref('int_hourly_report') }} as f
        left join {{ ref('int_child_invoices') }} as c
            on f.invoice_id = c.invoice_id
    where
        f.type in ('health_allowance_plan_cost', 'health_allowance')
        and c.status in ('paid', 'processing')
    group by all
),

entities as (
    select distinct
        ec.contract_oid,
        eors.eor_legal_name
    from {{ ref('int_eor_contracts') }} as ec
        left join {{ ref('int_eors') }} as eors
            on ec.eor_id = eors.eor_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
            'b.contract_oid',
            'b.reported_month',
            'b.health_insurance_provider_name',
            'b.health_insurance_plan_name']) }} as unique_key,
        b.contract_oid,
        fc.contract_id,

        -- Strings
        b.employee_name,
        b.health_insurance_provider_name,
        b.health_insurance_plan_name,
        b.country_prefix,
        b.country,
        e.eor_legal_name,

        -- Numerics
        b.number_of_dependents_on_plan,
        b.number_of_adult_dependents_on_plan,
        b.number_of_child_dependents_on_plan,
        b.employee_coverage_cost_usd,
        b.adult_dependent_coverage_cost_usd,
        b.child_dependent_coverage_cost_usd,
        coalesce(
            b.employee_coverage_cost_usd
            + b.adult_dependent_coverage_cost_usd * coalesce(b.number_of_adult_dependents_on_plan, 0)
            + b.child_dependent_coverage_cost_usd * coalesce(b.number_of_child_dependents_on_plan, 0),
            0
        ) as full_contract_coverage_cost_usd,
        b.allianz_total_cost_usd,
        case
            when b.allianz_total_cost_usd > 0 then 5
            when b.allianz_total_cost_usd is not null then 0
        end as allianz_fee_usd,
        b.number_of_duplicate_records,
        c.exchange_rate,
        di.invoice_health_allowance_plan_cost,
        di.invoice_health_allowance_markup,

        -- Booleans
        regexp_like(b.contract_oid, '^[0-9]+$') as is_numeric_contract_oid,

        -- Dates
        b.reported_month,
        c.effective_date,

        -- Timestamps
        b.fivetran_synced_at
        -- Semi-structured data
    from stg_monthly_employee_benefits_healthcare as b
        left join netsuite_currency as c
            on
                b.country_prefix = c.mapping_country_code
                and b.reported_month = c.month
        left join int_finance_contracts as fc
            on b.contract_oid = fc.contract_oid
        left join deel_invoice as di
            on
                fc.contract_id = di.contract_id
                and b.reported_month = di.month
        left join entities as e
            on b.contract_oid = e.contract_oid
)

select *
from final
