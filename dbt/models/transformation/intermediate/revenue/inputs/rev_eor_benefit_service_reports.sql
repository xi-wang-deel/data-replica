--rev_eor_benefit_service_reports

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 10
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

invoice_data as (
    select
        sr.servicereports_id as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        sr.contract_id,
        inv.status,
        inv.transaction_id,
        inv.created_at as invoice_created_at,
        coalesce(inv.issued_at, inv.created_at) as invoice_issued_at,
        inv.paid_at as invoice_paid_at,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.currency as invoice_currency,
        coalesce(inv.currency_rates['rates'][inv.currency], 1)::numeric(38, 8) as inv_rate,
        iff(inv.currency not like 'USD%' and inv_rate = 1, c.fx_rate_from_forex, inv_rate) as fx_rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
        sum(iff(sr.type = 'health_benefit', sr.amount, 0)) as health_benefit_amount,
        sum(iff(sr.type = 'health_allowance', sr.amount, 0)) as health_allowance_amount,
        sum(iff(sr.type = 'life_insurance_fee', sr.amount, 0)) as life_insurance_fee_amount,
        sum(
            case
                when sr.type in ('pension') and sr.amount in (0, 14, 15) then sr.amount
                when sr.type in ('pension_fee') then sr.amount
                else 0
            end
        ) as pension_fee_amount,
        --sum(iff(sr.type in ('pension', 'pension_fee'), iff(sr.amount = 0, 0, 15), 0)) as pension_fee_usd,
        sum(iff(sr.type not in ('health_benefit', 'pension', 'pension_fee', 'health_allowance', 'life_insurance_fee'), sr.amount, 0))
            as health_fee_amount
    from
        {{ ref('stg_deel_public__invoice') }} as inv
        inner join {{ ref('stg_deel_public__service_reports') }} as sr
            on inv.invoice_id = sr.invoice_id
        left join conversion as c
            on
                inv.currency = c.to_currency
                and inv.issued_at::date = c.conversion_date

    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and (
            sr.type in ('health_benefit', 'pension', 'pension_fee', 'health_insurance_fee', 'health_allowance', 'life_insurance_fee')
            or (sr.type = 'other' and lower(sr.description) in ('insurance fee', 'health insurance fee'))
        )
        and inv.type not in ('EOR_DEPOSIT', 'CREDIT_NOTE')
    group by all
),

union_health_insurance_amount_realized as (
    select
        ec.contract_id,
        date_trunc('month', ec.dbt_valid_from) as date_month,
        max(ec.health_insurance_amount_realized) as premium_paid,
        max(ec.employee_selected_health_plan_id) as employee_selected_health_plan_id
    from {{ ref('eor_contract_snapshot') }} as ec
    where ec.dbt_valid_from < '2023-01-01'
    group by 1, 2

    union all

    select
        bec.contract_id,
        date_trunc(month, ecb.created_at) as date_month,
        max(ecb.final_employee_contribution) as premium_paid,
        max(ecb.employee_selected_plan_id) as employee_selected_health_plan_id
    from
        {{ ref('stg_deel_public__eor_contract_benefits') }} as ecb
        left join {{ ref('stg_deel_public__eor_contracts') }} as bec
            on ecb.eor_contract_id = bec.eor_contract_id
    group by 1, 2
),

final as (
    select
        inv.report_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.contract_id,
        inv.status as invoice_status,
        inv.transaction_id,
        inv.invoice_created_at,
        inv.invoice_issued_at,
        inv.invoice_paid_at,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.invoice_currency,
        inv.fx_risks,
        inv.fx_rate,
        c.contract_oid,
        c.currency as contract_currency,
        cli.name as client_name,
        cli.email as client_email,
        cli.country as client_country,
        es.job_title,
        es.employee_legal_name,
        es.employee_email,
        es.employment_type,
        eor_c.employment_country as employment_country,
        case
            when
                eor_c.employment_country = 'US'
                and inv.invoice_issued_at between '2021-06-01' and '2021-09-30'
                and inv.health_fee_amount = 0
                and inv.health_benefit_amount > 30 then inv.health_benefit_amount - 30
            else inv.health_benefit_amount
        end as health_benefit,
        health_benefit / inv.fx_rate as health_benefit_usd,
        case
            when
                eor_c.employment_country = 'US'
                and inv.invoice_issued_at between '2021-06-01' and '2021-09-30'
                and inv.health_benefit_amount > 30 then 30
            else inv.health_fee_amount
        end as health_fee,
        health_fee / inv.fx_rate as health_fee_usd,
        inv.health_allowance_amount,
        inv.health_allowance_amount / inv.fx_rate as health_allowance_usd,
        inv.pension_fee_amount,
        inv.pension_fee_amount / inv.fx_rate as pension_fee_usd,
        inv.life_insurance_fee_amount,
        inv.life_insurance_fee_amount / inv.fx_rate as life_insurance_fee_usd,
        iff(health_benefit_usd > 0 or health_allowance_usd > 0, hiar.premium_paid, 0) as insurance_premium_paid,
        insurance_premium_paid as insurance_premium_paid_usd,
        hiar.date_month
        -- Elijah removed the revenue_premium_share_usd logic from this model on 2023-02-16. Please use logic from base_eor_healthcare_events in the future
    from invoice_data as inv
        inner join {{ ref('stg_deel_public__contract') }} as c
            on inv.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__profile') }} as cli
            on c.client_profile_id = cli.profile_id
        inner join {{ ref('stg_deel_public__eor_contracts') }} as eor_c
            on c.contract_id = eor_c.contract_id
        inner join {{ ref('stg_deel_public_eor__eor_sow') }} as es
            on
                eor_c.eor_contract_id = es.eor_contract_id
                and es.status = 'active'
        left join union_health_insurance_amount_realized as hiar
            on
                inv.contract_id = hiar.contract_id
                and hiar.date_month = date_trunc('month', inv.invoice_issued_at)

)

select *
from final
