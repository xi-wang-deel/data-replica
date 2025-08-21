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
        'thanksben' as source,
        number_of_dependents_on_plan,
        case
            when number_of_dependents_on_plan > 0 then 1
            when number_of_dependents_on_plan = 0 then 0
        end as number_of_adult_dependents_on_plan,
        case
            when number_of_dependents_on_plan > 1 then number_of_dependents_on_plan - number_of_adult_dependents_on_plan
            when number_of_dependents_on_plan <= 1 then 0
        end as number_of_child_dependents_on_plan,
        sum(employee_coverage_cost_usd) as employee_coverage_cost_usd,
        sum(adult_dependent_coverage_cost_usd) as adult_dependent_coverage_cost_usd,
        sum(child_dependent_coverage_cost_usd) as child_dependent_coverage_cost_usd,
        sum(allianz_total_cost_usd) as allianz_total_cost_usd,
        count(*) - 1 as number_of_duplicate_records,
        reported_month,
        fivetran_synced_at
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    where reported_month is not null
    group by all

    union all

    select
        allianz_only_contract_oid as contract_oid,
        null as employee_name,
        null as health_insurance_provider_name,
        null as health_insurance_plan_name,
        null as country_prefix,
        null as country,
        'allianz' as source,
        null as number_of_dependents_on_plan,
        null as number_of_adult_dependents_on_plan,
        null as number_of_child_dependents_on_plan,
        null as employee_coverage_cost_usd,
        null as adult_dependent_coverage_cost_usd,
        null as child_dependent_coverage_cost_usd,
        sum(allianz_only_total) as allianz_total_cost_usd,
        count(*) - 1 as number_of_duplicate_records,
        allianz_only_reported_month as reported_month,
        fivetran_synced_at
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    where allianz_only_reported_month is not null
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
        and extract(day from cr.effective_date) = 4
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

pre_final as (
    select
        b.contract_oid,
        fc.contract_id,

        b.employee_name,
        b.health_insurance_provider_name,
        b.health_insurance_plan_name,
        b.country_prefix,
        b.country,
        e.eor_legal_name,
        case
            when b.source = 'allianz'
                then case when di.invoice_health_allowance_plan_cost is null then 'allianz_only' else 'thanksben_missing' end
            when b.source = 'thanksben'
                then case
                        when b.allianz_total_cost_usd is null
                            then case when di.invoice_health_allowance_plan_cost is null then 'thanksben_only' else 'allianz_missing' end
                        else case when di.invoice_health_allowance_plan_cost is null then 'invoice_missing' else 'all_three_present' end
                    end
        end as match_case_description,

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
        case when regexp_like(b.contract_oid, '^[0-9]+$') or b.contract_oid = ''
            then false
            else true
        end as is_valid_contract_oid,

        case when abs(full_contract_coverage_cost_usd - allianz_total_cost_usd - allianz_fee_usd) < 6
            then true
            else false
        end as is_allianz_contract_reconciled,

        case when abs(full_contract_coverage_cost_usd - (di.invoice_health_allowance_plan_cost - di.invoice_health_allowance_markup) * c.exchange_rate) < 6
            then true
            else false
        end as is_invoice_contract_reconciled,

        case when abs(allianz_total_cost_usd + allianz_fee_usd - (di.invoice_health_allowance_plan_cost - di.invoice_health_allowance_markup) * c.exchange_rate) < 6
            then true
            else false
        end as is_invoice_allianz_reconciled,

        case when is_allianz_contract_reconciled and is_invoice_contract_reconciled and is_invoice_allianz_reconciled then 'Case 00: Full reconciliation | All amounts match'
            when is_allianz_contract_reconciled and is_invoice_contract_reconciled
                then 'Case 01.01: Single mismatch | Contract amount matches both | Allianz and invoice don`t match'
            when is_allianz_contract_reconciled and is_invoice_allianz_reconciled
                then 'Case 01.02: Single mismatch | Allianz amount matches both | Contract and invoice don`t match'
            when is_invoice_contract_reconciled and is_invoice_allianz_reconciled
                then 'Case 01.03: Single mismatch | Invoice amount matches both | Contract and Allianz don`t match'
            when is_allianz_contract_reconciled
                then 'Case 02.01: Double mismatch | Allianz amount matches contract | Contract and Allianz don`t match'
            when is_invoice_contract_reconciled
                then 'Case 02.02: Double mismatch | Invoice amount matches contract | Contract and Allianz don`t match'
            when is_invoice_allianz_reconciled
                then 'Case 02.03: Double mismatch | Allianz amount matches invoice | Contract and Allianz don`t match'
            when not(is_allianz_contract_reconciled or is_invoice_contract_reconciled or is_invoice_allianz_reconciled)
                then 'Case 03: Full mismatch'
            else 'Case 09: Other'
        end as reconciliation_case_description,

        b.reported_month,
        b.fivetran_synced_at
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
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
            'contract_oid',
            'reported_month',
            'health_insurance_provider_name',
            'health_insurance_plan_name']) }} as unique_key,
        contract_oid,
        contract_id,

        -- Strings
        employee_name,
        health_insurance_provider_name,
        health_insurance_plan_name,
        country_prefix,
        country,
        eor_legal_name,
        match_case_description,
        reconciliation_case_description,

        -- Numerics
        number_of_dependents_on_plan,
        number_of_adult_dependents_on_plan,
        number_of_child_dependents_on_plan,
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
        full_contract_coverage_cost_usd,
        allianz_total_cost_usd,
        allianz_fee_usd,
        number_of_duplicate_records,
        exchange_rate,
        invoice_health_allowance_plan_cost,
        invoice_health_allowance_markup,

        -- Booleans
        is_valid_contract_oid,
        is_allianz_contract_reconciled,
        is_invoice_contract_reconciled,
        is_invoice_allianz_reconciled,

        -- Dates
        reported_month,
        -- Timestamps
        fivetran_synced_at
        -- Semi-structured data
    from pre_final
)

select *
from final
