-- int_churn_and_retention_quarterly

{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['hourly']
  )
}}

with contract_revenue_main as ( -- main revenue data grouped by quarter
    select
        date_trunc('quarter', r.revenue_date) as quarter,
        r.organization_id,
        r.contract_id,
        count(distinct date_trunc('month', r.revenue_date)) as count_months,
        round(sum(r.revenue_in_usd),2) as revenue_in_usd,
        round(sum(r.revenue_in_local_currency),2) as revenue_in_local_currency,
        (round(sum(r.revenue_in_usd),2) / count(distinct date_trunc('month', r.revenue_date))) * 3 as revenue_in_usd_quarterly,
        (round(sum(r.revenue_in_local_currency),2) / count(distinct date_trunc('month', r.revenue_date))) * 3 as revenue_in_local_quarterly
    from
        {{ ref('fact_revenues_base') }} as r
        join {{ ref('int_revenue_stream') }} as rs
            on rs.revenue_stream_id = r.revenue_stream_id
    where
        rs.is_saas = true
        and r.contract_id is not null
--         and organization_id in (4621, 64428, 71812, 42332, 7777, 25883)
    group by 1, 2, 3
),

contract_activity_with_prev as ( -- modeling 2 months in the future to label risk and no payment for missing revenues
    select
        prev.quarter + interval '1 quarter' as analysed_quarter,
        prev.organization_id,
        prev.contract_id,
        iff(curr.revenue_in_local_currency is null, 'no payment', 'active') as init_activity_type,
        prev.count_months as prev_months,
        prev.revenue_in_usd as prev_revenue,
        prev.revenue_in_local_currency as prev_revenue_local,
        prev.revenue_in_usd_quarterly as prev_revenue_quarter,
        prev.revenue_in_local_quarterly as prev_revenue_local_quarter,
        curr.count_months as current_months,
        curr.revenue_in_usd as current_revenue,
        curr.revenue_in_local_currency as current_revenue_local,
        curr.revenue_in_usd_quarterly as current_revenue_quarter,
        curr.revenue_in_local_quarterly as current_revenue_local_quarter
    from
        contract_revenue_main prev
        left join contract_revenue_main curr
            on curr.quarter = prev.quarter + interval '1 quarter'
            and curr.organization_id = prev.organization_id
            and curr.contract_id = prev.contract_id
),

new_contracts as ( -- account for contracts first month
    select
        curr.quarter,
        curr.organization_id,
        curr.contract_id,
        'new' as init_activity_type,
        sum(curr.revenue_in_usd) as revenue_in_usd,
        sum(curr.revenue_in_local_currency) as revenue_in_local_currency,
        sum(curr.count_months) as count_months,
        sum(curr.revenue_in_usd_quarterly) as revenue_in_usd_quarterly,
        sum(curr.revenue_in_local_quarterly) as revenue_in_local_quarterly
    from
        contract_revenue_main curr
        left join contract_revenue_main prev
            on prev.quarter = curr.quarter - interval '1 quarter'
            and prev.organization_id = curr.organization_id
            and prev.contract_id = curr.contract_id
    where prev.organization_id is null -- filters for only new
    group by 1, 2, 3, 4

),

contract_initial_activity as ( -- create union for activity (including risk, churn, and new)
    select *
    from contract_activity_with_prev

    union all

    select
        quarter as analysed_quarter,
        organization_id,
        contract_id,
        init_activity_type,
        null as prev_months,
        null as prev_revenue,
        null as prev_revenue_local,
        null as prev_revenue_quarter,
        null as prev_revenue_local_quarter,
        count_months,
        revenue_in_usd,
        revenue_in_local_currency,
        revenue_in_usd_quarterly,
        revenue_in_local_quarterly
    from new_contracts
),

first_quarter_by_contract as (
    select
        contract_id,
        min(analysed_quarter) as contract_first_quarter
    from contract_initial_activity
    group by 1
),

first_quarter_by_org as (
    select
        organization_id,
        min(analysed_quarter) as org_first_quarter
    from contract_initial_activity
    group by 1
),

contract_initial_activity_with_lag as ( -- perform lags for previous values
    select
        ia.analysed_quarter,
        ia.organization_id,
        fmbo.org_first_quarter,
        fmbo.org_first_quarter = ia.analysed_quarter as is_org_first_quarter,
        ia.contract_id,
        fmbc.contract_first_quarter,
        fmbc.contract_first_quarter = ia.analysed_quarter as is_contract_first_quarter,
        ia.prev_revenue,
        ia.prev_revenue_local,
        ia.prev_revenue_quarter,
        ia.prev_revenue_local_quarter,
        ia.current_revenue,
        ia.current_revenue_local,
        ia.current_revenue_quarter,
        ia.current_revenue_local_quarter,
        ia.current_months,
        ia.init_activity_type,
        lag(ia.init_activity_type) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_quarter asc) as prev_activity_type,
        lag(ia.prev_revenue_quarter) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_quarter asc) as prev_revenue_2q,
        lag(ia.prev_revenue_local_quarter) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_quarter asc) as prev_revenue_2q_local,
        coalesce(ia.current_revenue_local, 0) - iff(prev_activity_type = 'no payment', 0, coalesce(ia.prev_revenue_local_quarter, prev_revenue_2q_local, 0)) as revenue_diff_local,
        coalesce(ia.current_revenue, 0) - iff(prev_activity_type = 'no payment', 0, coalesce(ia.prev_revenue_quarter, prev_revenue_2q, 0)) as revenue_diff
    from
        contract_initial_activity as ia
        left join first_quarter_by_contract as fmbc
            on fmbc.contract_id = ia.contract_id
        left join first_quarter_by_org as fmbo
            on fmbo.organization_id = ia.organization_id
),

contract_churn as (
    select
        analysed_quarter,
        contract_id,
        case
            when is_contract_first_quarter = true and is_org_first_quarter = true then 'new'
            when is_contract_first_quarter = true and is_org_first_quarter = false then 'upsell'
            when (revenue_diff = 0 or revenue_diff_local = 0) and prev_activity_type in ('new', 'active') then 'flat'
            when revenue_diff < 0 and init_activity_type = 'active' then 'price down'
            when revenue_diff > 0 and init_activity_type = 'active' then 'price up'
            when init_activity_type = 'new' and is_contract_first_quarter = false and (revenue_diff = 0) then 'saved flat'
            when init_activity_type = 'new' and is_contract_first_quarter = false and revenue_diff > 0 then 'saved price up'
            when init_activity_type = 'new' and is_contract_first_quarter = false and revenue_diff < 0 then 'saved price down'
            else init_activity_type
        end as contract_activity_type,
--         coalesce(curr_revenue_stream, prev_revenue_stream) is not null and
        coalesce(current_revenue, prev_revenue) = 0 as is_contract_free,
        contract_first_quarter,
        is_contract_first_quarter,
        contract_activity_type in ('saved flat', 'saved price up', 'saved price down') as is_contract_saved,
        organization_id,
        org_first_quarter,
        is_org_first_quarter,

        iff(contract_activity_type not in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_expected,
        iff(contract_activity_type in ('new', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_new,
        iff(contract_activity_type in ('upsell'), 1, 0) as contracts_upsell,
        iff(contract_activity_type in ('price up'), 1, 0) as contracts_price_up,
        iff(contract_activity_type in ('flat'), 1, 0) as contracts_flat,
        iff(contract_activity_type in ('price down'), 1, 0) as contracts_price_down,
        iff(contract_activity_type in ('no payment'), 1, 0) as contracts_no_payment,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 1, null) as contracts_new_inclusive,
        iff(contract_activity_type not in ('at risk', 'no payment'), 1, 0) as contracts_realized,
        iff(contract_activity_type not in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_retained,
        current_months,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue_quarter, 0)) as mrr_expected,
        iff(contract_activity_type in ('new', 'saved flat', 'saved price up', 'saved price down'), revenue_diff, null) as mrr_new,
        iff(contract_activity_type in ('upsell'), revenue_diff, null) as mrr_upsell,
        iff(contract_activity_type in ('price up'), revenue_diff, null) as mrr_price_up,
        iff(contract_activity_type in ('flat'), revenue_diff, null) as mrr_flat,
        iff(contract_activity_type in ('price down'), revenue_diff, null) as mrr_price_down,
        iff(contract_activity_type in ('no payment'), revenue_diff, null) as mrr_no_payment,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), revenue_diff, null) as mrr_new_inclusive,
        iff(contract_activity_type in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue_quarter, 0)) as mrr_retained,
        coalesce(current_revenue, 0) as mrr_realized,
        revenue_diff as mrr_diff

    from contract_initial_activity_with_lag
    where
        analysed_quarter not in (date_trunc('quarter', current_timestamp()) + interval '1 quarter')
        and organization_id is not null
),

organization_aggregate_main as (
    select
        organization_id,
        is_org_first_quarter,
        analysed_quarter,
        sum(mrr_expected) as mrr_expected,
        sum(mrr_diff) as mrr_diff,
        sum(mrr_realized) as mrr_realized,
        sum(mrr_no_payment) as mrr_no_payment,
        sum(mrr_flat) as mrr_flat,
        sum(mrr_new_inclusive) as mrr_new_inclusive,
        sum(contracts_expected) as contracts_expected,
        sum(contracts_realized) as contracts_realized,
        sum(contracts_new_inclusive) as contracts_new_inclusive,
        sum(contracts_upsell) as contracts_upsell
    from contract_churn
    group by 1, 2, 3
),

organization_churn as (
    select
        organization_id,
        is_org_first_quarter,
        analysed_quarter,
        case
            when is_org_first_quarter = true then 'new'
            when contracts_realized = 0 then 'churn'
            when is_org_first_quarter = false and contracts_expected = 0 and ifnull(contracts_new_inclusive, 0) = contracts_realized then 'return after churn'
            when
                round((mrr_realized + (ifnull(mrr_flat, 0) * -1)) - mrr_expected, 2) between -1 and 1 -- use between boundary due to rounding
                    or mrr_realized = mrr_expected then 'flat'
            when mrr_realized > mrr_expected then 'growth'
            when mrr_realized < mrr_expected then 'contraction'
        end as organization_activity_type,
        iff(organization_activity_type not in ('new', 'return after churn'), 1, 0) as orgs_expected,
        iff(organization_activity_type in ('new', 'return after churn'), 1, 0) as orgs_new,
        iff(organization_activity_type in ('growth'), 1, 0) as orgs_growth,
        iff(organization_activity_type in ('flat'), 1, 0) as orgs_flat,
        iff(organization_activity_type in ('contraction'), 1, 0) as orgs_contraction,
        iff(organization_activity_type in ('churn'), 1, 0) as orgs_churned,
        iff(organization_activity_type not in ('new', 'return after churn', 'churn'), 1, 0) as orgs_retained,
        iff(organization_activity_type not in ('churn'), 1, 0) as orgs_active,
        case when organization_activity_type = 'return after churn' then lag(analysed_quarter) over (partition by organization_id order by analysed_quarter asc) end as prev_org_churn_quarter
    from organization_aggregate_main
),

organization_latest_quarter as (
    select
        organization_id,
        max(analysed_quarter) as latest_org_quarter,
        max(iff(organization_activity_type = 'churn', analysed_quarter, null)) as latest_org_churn_quarter
    from organization_churn
    group by 1
),

organization_is_latest_churn as (
    select
        organization_id,
        organization_activity_type = 'churn' as is_org_latest_churn
    from
        organization_churn
    qualify row_number() over(partition by organization_id order by analysed_quarter desc) = 1
),

contract_latest_quarter as (
    select
        contract_id,
        max(analysed_quarter) as latest_contract_quarter,
        max(iff(contract_activity_type = 'no payment', analysed_quarter, null)) as latest_contract_churn_quarter
    from contract_churn
    group by 1
),

contract_is_latest_no_payment as (
    select
        contract_id,
        contract_activity_type = 'no payment' as is_contract_latest_churn
    from
        contract_churn
    qualify row_number() over(partition by contract_id order by analysed_quarter desc) = 1
),

final as (
    select
        {{ dbt_utils.surrogate_key(['c.analysed_quarter', 'c.contract_id', 'c.organization_id']) }} as unique_key,
        c.analysed_quarter,
        c.contract_id,
        c.contract_activity_type,
        case
            when c.contract_activity_type = 'no payment' and ((clm.latest_contract_churn_quarter != c.analysed_quarter) or clnp.is_contract_latest_churn = false) then false
            when c.contract_activity_type = 'no payment' and clm.latest_contract_churn_quarter = c.analysed_quarter and clnp.is_contract_latest_churn = true then true
        end as is_contract_churn_final,
        o.organization_activity_type,
        case
            when o.organization_activity_type = 'churn' and ((olm.latest_org_churn_quarter != c.analysed_quarter) or olc.is_org_latest_churn = false) then false
            when o.organization_activity_type = 'churn' and olm.latest_org_churn_quarter = c.analysed_quarter and olc.is_org_latest_churn = true then true
        end as is_org_churn_final,
        c.is_contract_free,
        c.contract_first_quarter,
        c.is_contract_first_quarter,
        c.is_contract_saved,
        c.organization_id,
        c.org_first_quarter,
        c.is_org_first_quarter,
        o.prev_org_churn_quarter,
        c.contracts_expected,
        c.contracts_new,
        c.contracts_upsell,
        c.contracts_price_up,
        c.contracts_flat,
        c.contracts_price_down,
        c.contracts_no_payment,
        c.contracts_realized,
        c.contracts_retained,
        c.current_months,
        c.mrr_expected,
        c.mrr_new,
        c.mrr_upsell,
        c.mrr_price_up,
        c.mrr_flat,
        abs(c.mrr_price_down) as mrr_price_down,
        abs(c.mrr_no_payment) as mrr_no_payment,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        o.orgs_expected,
        o.orgs_new,
        o.orgs_growth,
        o.orgs_flat,
        o.orgs_contraction,
        o.orgs_churned,
        o.orgs_retained,
        o.orgs_active
    from
        contract_churn as c
        left join organization_churn as o
            on c.organization_id = o.organization_id
            and c.analysed_quarter = o.analysed_quarter
        left join organization_latest_quarter as olm
            on c.organization_id = olm.organization_id
        left join organization_is_latest_churn as olc
            on c.organization_id = olc.organization_id
        left join contract_latest_quarter as clm
            on clm.contract_id = c.contract_id
        left join contract_is_latest_no_payment as clnp
            on clnp.contract_id = c.contract_id
)

select *
from final
