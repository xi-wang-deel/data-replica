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
        employee_coverage_cost_usd,
        adult_dependent_coverage_cost_usd,
        child_dependent_coverage_cost_usd,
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
        sum(coalesce(allianz_only_total, 0)) as allianz_total_cost_usd,
        count(*) - 1 as number_of_duplicate_records,
        allianz_only_reported_month as reported_month,
        fivetran_synced_at
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    where allianz_only_reported_month is not null
    group by all
    having sum(coalesce(allianz_only_total, 0)) <> 0
),

forex as (
    select
        date_trunc(month, conversion_date) as month,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
    where extract(day from conversion_date) = 2
),

gf_fx_rates as (
    select
        date_trunc(month, gf_fx_date) as month,
        gf_currency as currency,
        gf_fx_rate_to_usd
    from {{ ref('stg_google_sheets_deel__monthly_employee_benefits_healthcare') }}
    where gf_fx_rate_to_usd is not null
),

conversion as (
    select
        f.month,
        f.to_currency as currency,
        coalesce(gf.gf_fx_rate_to_usd, f.fx_rate) as fx_rate
    from forex as f
        left join gf_fx_rates as gf
            on
                f.month = gf.month
                and f.to_currency = gf.currency
),

int_finance_contracts as (
    select distinct
        contract_id,
        contract_oid
    from {{ ref('int_finance_contracts') }}
),

g2n_item_source as (
    select *
    from {{ ref('int_g2n_report_items_flattened') }}
),

grouping_g2n_item as (
    select
        contract_oid,
        sum(private_medical_insurance) as private_medical_insurance,
        sum(health__wellness_allowance) as health__wellness_allowance,
        sum(health__wellness_allowance_allowance) as health__wellness_allowance_allowance,
        --sum(ee___private_health_insurance) as ee___private_health_insurance,
        --sum(ee___supplemental_health_insurance) as ee___supplemental_health_insurance,
        date_trunc(month, created_at) as created_month
    from g2n_item_source
    group by all
),

deel_invoice as (
    select
        f.contract_id,
        date_trunc(month, c.issued_at) as month,
        sum(f.total) as invoice_health_allowance_plan_cost,
        sum(f.total * 0.05) as invoice_health_allowance_markup,
        sum(case when fx.fx_rate > 0 then f.total / fx.fx_rate else f.total_usd end) as invoice_health_allowance_plan_cost_usd
    from {{ ref('int_hourly_report') }} as f
        left join {{ ref('int_child_invoices') }} as c
            on f.invoice_id = c.invoice_id
        left join conversion as fx
            on
                coalesce(f.currency, c.currency) = fx.currency
                and date_trunc(month, c.issued_at) = fx.month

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
                    when di.invoice_health_allowance_plan_cost is null then 'invoice_missing'
                    else 'all_three_present'
                end
        end as match_case_description,

        b.number_of_dependents_on_plan,
        b.number_of_adult_dependents_on_plan,
        b.number_of_child_dependents_on_plan,
        b.employee_coverage_cost_usd,
        b.adult_dependent_coverage_cost_usd,
        b.child_dependent_coverage_cost_usd,
        b.employee_coverage_cost_usd
        + coalesce(b.adult_dependent_coverage_cost_usd * b.number_of_adult_dependents_on_plan, 0)
        + coalesce(b.child_dependent_coverage_cost_usd * b.number_of_child_dependents_on_plan, 0) as full_contract_coverage_cost_usd,
        b.allianz_total_cost_usd,
        case
            when b.allianz_total_cost_usd > 0 then 5
            when b.allianz_total_cost_usd is not null then 0
        end as allianz_fee_usd,
        b.allianz_total_cost_usd + allianz_fee_usd as allianz_net_amount_usd,
        b.number_of_duplicate_records,
        di.invoice_health_allowance_plan_cost,
        di.invoice_health_allowance_markup,
        di.invoice_health_allowance_plan_cost - di.invoice_health_allowance_markup as invoice_net_amount,
        di.invoice_health_allowance_plan_cost_usd,
        di.invoice_health_allowance_plan_cost_usd * 0.05 as invoice_health_allowance_markup_usd,
        di.invoice_health_allowance_plan_cost_usd - invoice_health_allowance_markup_usd as invoice_net_amount_usd,
        case
            when coalesce(di.invoice_health_allowance_plan_cost, 0) <> 0
                then di.invoice_health_allowance_plan_cost_usd / di.invoice_health_allowance_plan_cost
        end as fx_rate,
        g2n.private_medical_insurance * fx_rate as private_medical_insurance,
        g2n.health__wellness_allowance * fx_rate as health__wellness_allowance,
        g2n.health__wellness_allowance_allowance * fx_rate as health__wellness_allowance_allowance,
        -- also add flag to check f=if there was a match with g2n
        not coalesce(regexp_like(b.contract_oid, '^[0-9]+$') or b.contract_oid = '', false) as is_valid_contract_oid,

        coalesce(abs(full_contract_coverage_cost_usd - allianz_net_amount_usd) < 6, false) as is_allianz_contract_reconciled,
        coalesce(abs(full_contract_coverage_cost_usd - invoice_net_amount_usd) < 6, false) as is_invoice_contract_reconciled,
        coalesce(abs(allianz_net_amount_usd - invoice_net_amount_usd) < 6, false) as is_invoice_allianz_reconciled,
        case
            when
                is_allianz_contract_reconciled and is_invoice_contract_reconciled and is_invoice_allianz_reconciled
                then 'Case 00: Full reconciliation | All amounts match'
            when is_allianz_contract_reconciled and is_invoice_contract_reconciled
                then 'Case 01.01: Single mismatch | Allianz and invoice don`t match'
            when is_allianz_contract_reconciled and is_invoice_allianz_reconciled
                then 'Case 01.02: Single mismatch | Invoice and Contract don`t match'
            when is_invoice_contract_reconciled and is_invoice_allianz_reconciled
                then 'Case 01.03: Single mismatch | Allianz and Contract don`t match'
            when is_allianz_contract_reconciled
                then 'Case 02.01: Double mismatch | Invoice amount doesn`t match Allianz and Contract'
            when is_invoice_contract_reconciled
                then 'Case 02.02: Double mismatch | Allianz amount doesn`t match Invoice and Contract'
            when is_invoice_allianz_reconciled
                then 'Case 02.03: Double mismatch | Contract amount doesn`t match Allianz and Invoice'
            when not (is_allianz_contract_reconciled or is_invoice_contract_reconciled or is_invoice_allianz_reconciled)
                then 'Case 03: Full mismatch'
            else 'Case 09: Other'
        end as reconciliation_case_description,
        case
            when allianz_net_amount_usd is null and invoice_net_amount is not null
                then 'NO ALLIANZ'
            when invoice_net_amount is null and allianz_net_amount_usd is not null
                then 'NO INVOICE'
            when not (is_allianz_contract_reconciled) and not (is_invoice_contract_reconciled)
                then
                    case
                        when is_invoice_allianz_reconciled then 'INVOICE ISSUE' -- not THANKSBEN issue
                        else 'BOTH ISSUE'
                    end
            when is_allianz_contract_reconciled and is_invoice_contract_reconciled and is_invoice_allianz_reconciled
                then 'OK'
            when not (is_allianz_contract_reconciled) and is_invoice_contract_reconciled
                then 'ALLIANZ ISSUE'
            when is_allianz_contract_reconciled and not (is_invoice_contract_reconciled and is_invoice_allianz_reconciled)
                then 'INVOICE ISSUE'
            else 'UNCLASSIFIED'
        end as group_description,

        b.reported_month,
        b.fivetran_synced_at
    from stg_monthly_employee_benefits_healthcare as b
        left join int_finance_contracts as fc
            on b.contract_oid = fc.contract_oid
        left join deel_invoice as di
            on
                fc.contract_id = di.contract_id
                and b.reported_month = di.month
        left join entities as e
            on b.contract_oid = e.contract_oid
        left join grouping_g2n_item as g2n
            on
                b.contract_oid = g2n.contract_oid
                and b.reported_month = g2n.created_month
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
        group_description,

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
        allianz_net_amount_usd,
        number_of_duplicate_records,
        invoice_health_allowance_plan_cost,
        invoice_health_allowance_markup,
        invoice_net_amount,
        invoice_health_allowance_plan_cost_usd,
        invoice_health_allowance_markup_usd,
        invoice_net_amount_usd,
        private_medical_insurance,
        health__wellness_allowance,
        health__wellness_allowance_allowance,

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
