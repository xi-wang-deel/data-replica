{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 28+34
with fees as (
    select
        inv.transaction_id,
        inv.invoice_id,
        inv.contract_id,
        null as real_contract_oid,
        null as real_contract_id,
        inv.profile_id,
        inv.team_id,
        'v1' as version,
        inv.paid_at,
        inv.currency,
        abs(inv.amount) as amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        ifNull(inv.currency_rates['rates'][inv.currency], 1)::numeric(38,8) as fx_rate,
        inv.currency_rates['risks'][inv.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        te.name as team_name,
        te.is_deel_shield,
        {{ dbt_greatest(['inv.dbt_valid_from', 'te.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'inv':true}, {'te':false}]) }} as stop_date
    from
        {{ ref('invoices_snapshot') }} inv
        left join {{ ref('teams_snapshot') }} te
            on te.team_id = inv.team_id
            and {{ join_snapshots('te', 'inv') }}
    where
        inv.created_at >= '2019-01-01' and inv.created_at < '2020-08-01'
        and inv.status = 'paid'
        and inv.contract_id in (-207, -208)

    union all

    select
        tr.transaction_id,
        inv.invoice_id,
        inv.contract_id,
        cs.contract_oid as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        tr.team_id,
        'v2' as version,
        inv.paid_at,
        tr.currency,
        round(abs(tr.amount) /
            iff(count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id) = 0,
                1,
                count(distinct cs.contract_oid) over(partition by inv.invoice_id, inv.team_id))
            ,2) as amount_per_contract,
        'saas_fee' as saas_type,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        te.name as team_name,
        te.is_deel_shield,
        {{ dbt_greatest(['tr.dbt_valid_from', 'inv.dbt_valid_from', 'te.dbt_valid_from', 'cs.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'tr':true}, {'inv':true}, {'te':false}, {'cs':true}]) }} as stop_date
    from
        {{ ref('transactions_snapshot') }} tr
        join {{ ref('invoices_snapshot') }} inv
            on inv.invoice_id = tr.invoice_id
            and {{ join_snapshots('inv', 'tr') }}
        left join {{ ref('teams_snapshot') }} te
            on te.team_id = inv.team_id
            and {{ join_snapshots('te', 'tr') }}
        left join {{ ref('contract_snapshot') }} cs
            on cs.team_id = te.team_id
            and {{ join_snapshots('cs', 'te') }}
            and coalesce(inv.issued_at, inv.created_at) between cs.effective_date and coalesce(cs.completed_at, '2999-12-12')
    where
        inv.created_at >= '2020-08-01'
        and tr.transaction_type = 'pay_out'
        and inv.status = 'paid'
        and inv.contract_id in (-207)
        and inv.contractor_profile_id = -100

    union all

    select
        tr.transaction_id,
        inv.invoice_id,
        inv.contract_id,
        case
            when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
            when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
        end as real_contract_oid,
        cs.contract_id as real_contract_id,
        inv.profile_id,
        tr.team_id,
        'v2' as version,
        inv.paid_at,
        tr.currency,
        abs(tr.amount) as amount,
        iff(inv.contract_id = -221, 'deel_premium', 'saas_fee') as saas_type,
        coalesce(inv.currency_rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
        inv.currency_rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        inv.currency_rates['risk']::numeric(38,8) as fx_risk,
        te.name as team_name,
        te.is_deel_shield,
        {{ dbt_greatest(['tr.dbt_valid_from', 'inv.dbt_valid_from', 'te.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'tr':true}, {'inv':true}, {'te':false}]) }} as stop_date
    from
        {{ ref('transactions_snapshot') }} tr
        join {{ ref('invoices_snapshot') }} inv
            on inv.invoice_id = tr.invoice_id
            and {{ join_snapshots('inv', 'tr') }}
        left join {{ ref('teams_snapshot') }} te
            on te.team_id = tr.team_id
            and {{ join_snapshots('te', 'tr') }}
        left join {{ ref('contract_snapshot') }} cs
            on cs.contract_oid = (case
                    when inv.contract_id = -208 then trim(split_part(inv.description, 'for contract ', 2))
                    when inv.contract_id = -221 then trim(replace(split_part(inv.description, 'for contract ', 2), ' plus remainder of the notice period', ''))
                end)
            and cs.dbt_valid_to is null
    where
        inv.created_at >= '2020-08-01'
        and tr.transaction_type = 'pay_out'
        and inv.status = 'paid'
        and inv.contract_id in (-208, -221)
        and inv.contractor_profile_id = -100
)

select
    transaction_id,
    invoice_id,
    contract_id,
    real_contract_oid,
    real_contract_id,
    profile_id,
    team_id,
    version,
    paid_at,
    currency,
    amount,
    saas_type,
    fx_rate,
    fx_risks,
    fx_risk,
    team_name,
    is_deel_shield,
    round(amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)),2) as amount_usd,
    valid_from,
    stop_date
from fees



/*
TEST: New VS OLD data: https://docs.google.com/spreadsheets/d/1VSyZBZ6AHQBI5OYT2RpkSY3G3CyV1RfNC1-aQYzf448/edit#gid=0
NEW:
    select to_char(PAID_AT, 'YYYY-MM'), sum(amount_usd)
    from analytics.dbt_revenue.fact_revenues
    where revenue_stream = 'saasFees'
    group by 1
    order by 1

OLD:
    select to_char(rev."transactionAt", 'YYYY-MM'), sum(amount)
    from revenues_rds."Revenues" rev
    where rev."deletedAt" is null and rev.type = 'saasFees'
    group by 1
    order by 1
 */