-- rev_saas_fees_and_premium

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- 28+34
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

last_reve_per_contract as (
    select
        contract_id,
        to_char(revenue_date, 'YYYY-MM') as mth,
        sum(revenue_in_usd) as last_reve_per_contract
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream_id = 28
    group by 1,2
    qualify row_number() over(partition by contract_id order by mth desc) = 1
),

fees as (
    select
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        inv.status,
        null as real_contract_oid,
        null as real_contract_id,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        'v1' as version,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        inv.issued_at,
        inv.currency,
        abs(inv.amount) as rev_amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        ifnull(inv.currency_rates['rates'][inv.currency], 1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield,
        false as is_manually_modified,
        'Regular revenue' as modification_category
    from
        {{ ref('stg_deel_public__invoice') }} inv
        left join {{ ref('stg_deel_public__teams') }} te
            on inv.team_id = te.team_id
    where
        inv.created_at >= '2019-01-01'
        and inv.created_at < '2020-08-01'
        and ((inv.status = 'processing' and inv.paid_at is not null)
            or inv.is_paid = true)
        and inv.contract_id in (-207, -208)

    union all

    select
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        inv.status,
        cs.contract_oid as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        'v2' as version,
        iff(binv.invoice_id is null, coalesce(inv.paid_at, inv.money_received_at), inv.issued_at)::date as paid_at,
        inv.issued_at,
        inv.currency,
        round(coalesce(abs(inv.amount), coalesce(lrpc.last_reve_per_contract, 40)) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id)),2) as amount_per_contract,
        'saas_fee' as saas_type,
        coalesce(inv.currency_rates['rates'][inv.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield,
        iff(binv.invoice_id is null, false, true) as is_manually_modified,
        case
            when binv.invoice_id is not null then 'Fixed uncharged Feb23 revenues'
            else 'Regular revenue'
        end as modification_category
    from
        {{ ref('stg_deel_public__invoice') }} inv
        left join {{ ref('stg_deel_public__teams') }} te
            on inv.team_id = te.team_id
        left join {{ ref('stg_deel_public__contract') }} cs
            on cs.team_id = te.team_id
            and cs.contract_type not in ('eor', 'employee')
            and ifnull(inv.issued_at, inv.created_at) between cs.effective_date and ifnull(cs.completed_at, '2999-12-12')
        left join last_reve_per_contract lrpc
            on lrpc.contract_id = cs.contract_id
        left join {{ ref('broken_invoices_feb23_dr7510') }} binv
            on binv.invoice_id = inv.invoice_id
    where
        inv.created_at >= '2020-08-01'
        and ((inv.status = 'processing' and inv.paid_at is not null)
            or inv.is_paid = true
            or (binv.invoice_id is not null and inv.status in ('pending', 'processing', 'paid')))
        and inv.contract_id in (-207)
        and inv.contractor_profile_id = -100

    union all

    select
        inv.transaction_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.root_invoice_id,
        inv.contract_id,
        inv.description,
        inv.status,
        case
            when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
            when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
        end as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        'v2' as version,
        coalesce(inv.paid_at, inv.money_received_at) as paid_at,
        case
            when inv.contract_id = -232 and inv.paid_at < '2023-04-07' then '2023-02-' || least(to_char(inv.issued_at, 'DD'), '28') -- CFO decision to move 365k revenue from March'23 to Feb'23
            else inv.issued_at
        end as issued_at,
        inv.currency as currency,
        coalesce(abs(inv.amount), coalesce(lrpc.last_reve_per_contract, 40)) as rev_amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        coalesce(inv.currency_rates['rates'][inv.currency],1)::numeric(38,8) as rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as _fx_rate,
        te.is_deel_shield,
        iff(binv.invoice_id is null or inv.contract_id = -232, false, true) as is_manually_modified,
        case
            when binv.invoice_id is not null then 'Missing SaaS Fees from Feb23'
            when inv.contract_id = -232 then 'Missing SaaS Fees from Sept-Dec 2022'
            else 'Regular revenue'
        end as modification_category
    from
        {{ ref('stg_deel_public__invoice') }} inv
        left join {{ ref('stg_deel_public__teams') }} te
            on inv.team_id = te.team_id
        left join {{ ref('stg_deel_public__contract') }} cs
            on cs.contract_oid = case
                                    when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
                                    when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
                                end
        left join last_reve_per_contract lrpc
            on lrpc.contract_id = cs.contract_id
        left join {{ ref('broken_invoices_feb23_dr7510') }} binv
            on binv.invoice_id = inv.invoice_id
    where
        inv.created_at >= '2020-08-01'
        and ((inv.status = 'processing' and inv.paid_at is not null)
            or inv.is_paid = true
            or (binv.invoice_id is not null and inv.status in ('pending', 'processing', 'paid')))
        and inv.contract_id in (-208, -221, -232) -- 208 Saas fee PER CONTRACT contract, 221 Deel Guarantee contract, Missing SaaS Fees Contract
        and inv.contractor_profile_id = -100
),

latest_paid_date_for_modified_invoices as (
    select
        real_contract_id,
        least(to_char(max(paid_at), 'DD'), '28') as day_latest_paid_at_before_mistake_in_feb23
    from fees
    where
        paid_at < '2023-02-01'
    group by 1
),

final as (
    select
       {{ dbt_utils.generate_surrogate_key(['fees.transaction_id', 'fees.invoice_id', 'fees.real_contract_oid', 'fees.team_id']) }} as unique_key,
        fees.transaction_id,
        fees.invoice_id,
        fees.invoice_oid,
        fees.root_invoice_id,
        fees.contract_id,
        fees.description,
        fees.real_contract_oid,
        fees.real_contract_id,
        fees.profile_id,
        fees.team_id,
        fees.organization_id,
        fees.status,
        fees.version,
        iff(fees.is_manually_modified = false, fees.paid_at,
            ('2023-02-' || coalesce(lpd.day_latest_paid_at_before_mistake_in_feb23, '27'))::date) as paid_at,
        coalesce(fees.issued_at, fc.issued_at) as issued_at, -- coalesce(fc.first_due_date, fc.last_due_date, fees.issued_at) this dates were giving wrong results
        fees.currency,
        fees.saas_type,
        fees._fx_rate,
        c.fx_rate_from_forex,
        iff(fees.currency not like 'USD%' and fees.rate = 1, c.fx_rate_from_forex, fees._fx_rate) as fx_rate,
        fees.fx_risks,
        fees.fx_risk,
        fees.is_deel_shield,
        fees.rev_amount,
        -- fx_rate exists inside fact_invoices so can't use snowflake alias
        fees.rev_amount / iff(fees.currency not like 'USD%' and fees.rate = 1, c.fx_rate_from_forex, fees._fx_rate) as amount_usd,
        fees.is_manually_modified,
        lpd.day_latest_paid_at_before_mistake_in_feb23,
        fees.modification_category
    from
        fees
        left join {{ ref('base_invoices') }} fc
            on fc.invoice_id = fees.root_invoice_id
        left join conversion c
            on fees.currency = c.to_currency
            and fees.paid_at::date = c.conversion_date
        left join latest_paid_date_for_modified_invoices lpd
            on lpd.real_contract_id = fees.real_contract_id
)

select *
from final
