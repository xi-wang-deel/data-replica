-- rev_eor_benefit_hourly_reports.sql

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
        hr.hourly_report_id::number(38, 0) as report_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.contract_id,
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
        c.fx_rate_from_forex,
        iff(inv.currency not like 'USD%' and inv_rate = 1, c.fx_rate_from_forex, inv_rate) as fx_rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38, 8) as fx_risks,
        sum(iff(hr.type = 'health_benefit', hr.total / fx_rate, 0)) as health_benefit_usd,
        sum(iff(hr.type = 'health_allowance', hr.total / fx_rate, 0)) as health_allowance_usd,
        sum(
            case
                when hr.type in ('pension') and hr.total in (0, 14, 15) then hr.total
                when hr.type in ('pension_fee') then hr.total
                else 0
            end
        ) as pension_fee,
        --sum(iff(hr.type in ('pension', 'pension_fee'), iff(hr.total = 0, 0, 15), 0)) as pension_fee_usd,
        sum(iff(hr.type not in ('health_benefit', 'pension', 'pension_fee', 'health_allowance'), hr.total, 0)) as health_fee
    from
        {{ ref('stg_deel_public__invoice') }} as inv
        inner join {{ ref('stg_deel_public__hourly_report') }} as hr
            on inv.invoice_id = hr.invoice_id
        left join conversion as c
            on
                inv.currency = c.to_currency
                and inv.issued_at::date = c.conversion_date
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
        and (
            hr.type in ('health_benefit', 'pension', 'pension_fee', 'health_insurance_fee', 'health_allowance')
            or (hr.type = 'other' and lower(hr.description) in ('insurance fee', 'health insurance fee'))
        ) --noqa: PRS
    {{ dbt_utils.group_by(17) }}
),

union_health_insurance_amount_realized as (
    select
        ec.contract_id,
        date_trunc(month, ec.dbt_valid_from) as date_month,
        max(ec.health_insurance_amount_realized) as premium_paid,
        max(ec.employee_selected_health_plan_id) as employee_selected_health_plan_id
    from {{ ref('eor_contract_snapshot') }} as ec
    where ec.dbt_valid_from < '2023-01-01'
    group by 1, 2

    union all

    select
        bec.contract_id,
        date_trunc(month, ecb.dbt_valid_from) as date_month,
        max(ecb.final_employee_contribution) as premium_paid,
        max(ecb.employee_selected_plan_id) as employee_selected_health_plan_id
    from
        transformation.deel_public.eor_contract_benefits_snapshot as ecb
        left join {{ ref('base_eor_contracts') }} as bec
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
        inv.fx_rate_from_forex,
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
                and inv.health_fee = 0
                and inv.health_benefit_usd > 30 then inv.health_benefit_usd - 30
            else inv.health_benefit_usd
        end as health_benefit_usd,
        case
            when
                eor_c.employment_country = 'US'
                and inv.invoice_issued_at between '2021-06-01' and '2021-09-30'
                and inv.health_benefit_usd > 30 then 30
            else inv.health_fee
        end as health_fee,
        div0null(health_fee, inv.fx_rate) as health_fee_usd,
        inv.health_allowance_usd,
        inv.pension_fee,
        div0null(inv.pension_fee, inv.fx_rate) as pension_fee_usd,
        iff(health_benefit_usd > 0 or inv.health_allowance_usd > 0, hiar.premium_paid, 0) as insurance_premium_paid,
        insurance_premium_paid / inv.fx_rate as insurance_premium_paid_usd,
        hiar.date_month,
        coalesce(hprov.name, bp.name) as health_provider_name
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
                and hiar.date_month = date_trunc(month, inv.invoice_issued_at)
        left join {{ ref('dim_health_plan') }} as hp
            on hiar.employee_selected_health_plan_id = hp.health_plan_id
        left join {{ ref('dim_health_plan_groups') }} as hpg
            on hp.health_plan_group_id = hpg.health_plan_group_id
        left join {{ ref('dim_health_provider') }} as hprov
            on hpg.health_provider_id = hprov.health_provider_id
        left join {{ ref('dim_provider_plans') }} as pp
            on hiar.employee_selected_health_plan_id = pp.provider_plan_id
        left join {{ ref('dim_benefit_providers') }} as bp
            on pp.benefit_provider_id = bp.benefit_provider_id
)

select *
from final
