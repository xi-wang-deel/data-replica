{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['hourly']
  )
}}

with contract_revenue_main as ( -- main revenue data grouped by month
    select
        date_trunc('month', r.revenue_date) as mth,
        r.organization_id,
        r.contract_id,
        c.contract_type,
        c.contract_type_group,
        c.country as contract_country,
        c.completed_at as contract_completed_at,
        c.status as contract_status,
        listagg(distinct r.revenue_stream_id, ', ') within group(order by r.revenue_stream_id) as revenue_stream,
        listagg(distinct r.currency, ', ') within group(order by r.currency) as currency,
        round(sum(r.revenue_in_usd),2) as revenue_in_usd,
        round(sum(r.revenue_in_local_currency),2) as revenue_in_local_currency
    from
        {{ ref('fact_revenues_base') }} as r
        join {{ ref('int_revenue_stream') }} as rs
            on rs.revenue_stream_id = r.revenue_stream_id
        join {{ ref('stg_public__contract') }} as c
            on r.contract_id = c.contract_id
    where
        rs.revenue_stream_id in (5, 9, 28, 34)
        and r.contract_id is not null
--         and r.organization_id in (3546, 14231)
    group by 1, 2, 3, 4, 5, 6, 7, 8
),

contract_activity_with_prev as ( -- modeling 2 months in the future to label risk and no payment for missing revenues
    select
        prev.mth + interval '1 month' as analysed_month,
        prev.organization_id,
        prev.contract_id,
        prev.contract_type,
        prev.contract_type_group,
        prev.contract_country,
        prev.contract_completed_at,
        prev.contract_status,
        prev.revenue_stream as prev_revenue_stream,
        curr.revenue_stream as curr_revenue_stream,
        prev.currency as prev_currency,
        curr.currency as curr_currency,
        iff(curr.revenue_in_local_currency is null, 'at risk', 'active') as init_activity_type,
        prev.revenue_in_usd as prev_revenue,
        prev.revenue_in_local_currency as prev_revenue_local,
        curr.revenue_in_usd as current_revenue,
        curr.revenue_in_local_currency as current_revenue_local
    from
        contract_revenue_main prev
        left join contract_revenue_main curr
            on curr.mth = prev.mth + interval '1 month'
            and curr.organization_id = prev.organization_id
            and curr.contract_id = prev.contract_id

    union all

    select
        prev.mth + interval '2 month' as analysed_month,
        prev.organization_id,
        prev.contract_id,
        prev.contract_type,
        prev.contract_type_group,
        prev.contract_country,
        prev.contract_completed_at,
        prev.contract_status,
        prev.revenue_stream as prev_revenue_stream,
        curr.revenue_stream as curr_revenue_stream,
        prev.currency as prev_currency,
        curr.currency as curr_currency,
        iff(curr.revenue_in_local_currency is null, 'no payment', 'active') as init_activity_type,
        prev.revenue_in_usd as prev_revenue,
        prev.revenue_in_local_currency as prev_revenue_local,
        curr.revenue_in_usd as current_revenue,
        curr.revenue_in_local_currency as current_revenue_local
    from
        contract_revenue_main prev
        left join contract_revenue_main curr
            on curr.mth = prev.mth + interval '2 month'
            and curr.organization_id = prev.organization_id
            and curr.contract_id = prev.contract_id
    where curr.organization_id is null -- filters for only churned
),

new_contracts as ( -- account for contracts first month
    select
        curr.mth,
        curr.organization_id,
        curr.contract_id,
        curr.contract_type,
        curr.contract_type_group,
        curr.contract_country,
        curr.contract_completed_at,
        curr.contract_status,
        curr.revenue_stream as curr_revenue_stream,
        curr.currency as curr_currency,
        'new' as init_activity_type,
        sum(curr.revenue_in_usd) as revenue_in_usd,
        sum(curr.revenue_in_local_currency) as revenue_in_local_currency
    from
        contract_revenue_main curr
        left join contract_revenue_main prev
            on prev.mth = curr.mth - interval '1 month'
            and prev.organization_id = curr.organization_id
            and prev.contract_id = curr.contract_id
    where prev.organization_id is null -- filters for only new
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
),

contract_initial_activity as ( -- create union for activity (including risk, churn, and new)
    select *
    from contract_activity_with_prev
    qualify row_number() over(partition by analysed_month, organization_id, contract_id order by init_activity_type) = 1
    -- if one contracts is duplicated it means it has churn 1 + 2 months -- we should keep only 2mths
    union all

    select
        mth as analysed_month,
        organization_id,
        contract_id,
        contract_type,
        contract_type_group,
        contract_country,
        contract_completed_at,
        contract_status,
        null as prev_revenue_stream,
        curr_revenue_stream,
        null as prev_currency,
        curr_currency,
        init_activity_type,
        null as prev_revenue,
        null as prev_revenue_local,
        revenue_in_usd,
        revenue_in_local_currency
    from new_contracts
),

first_month_by_contract as (
    select
        contract_id,
        min(analysed_month) as contract_first_month
    from contract_initial_activity
    group by 1
),

first_month_by_org as (
    select
        organization_id,
        min(analysed_month) as org_first_month
    from contract_initial_activity
    group by 1
),

contract_initial_activity_with_lag as ( -- perform lags for previous values
    select
        ia.analysed_month,
        ia.organization_id,
        fmbo.org_first_month,
        fmbo.org_first_month = ia.analysed_month as is_org_first_month,
        ia.contract_id,
        ia.contract_type,
        ia.contract_type_group,
        ia.contract_country,
        ia.contract_status,
        fmbc.contract_first_month,
        fmbc.contract_first_month = ia.analysed_month as is_contract_first_month,
        ia.contract_completed_at,
        date_trunc(month, ia.contract_completed_at) = ia.analysed_month as is_contract_completed_month,
        date_trunc(month, ia.contract_completed_at) <= ia.analysed_month as is_contract_completed,
        ia.prev_revenue_stream,
        ia.curr_revenue_stream,
        ia.prev_currency,
        ia.curr_currency,
        ia.prev_revenue,
        ia.prev_revenue_local,
        ia.current_revenue,
        ia.current_revenue_local,
        ia.init_activity_type,
        lag(ia.init_activity_type) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_month asc) as prev_activity_type,
        lag(ia.prev_revenue) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_month asc) as prev_revenue_2mth,
        lag(ia.prev_revenue_local) over (partition by ia.organization_id, ia.contract_id order by ia.analysed_month asc) as prev_revenue_2mth_local,
        coalesce(ia.current_revenue_local, 0) - iff(prev_activity_type = 'no payment', 0, coalesce(ia.prev_revenue_local, prev_revenue_2mth_local, 0)) as revenue_diff_local,
        coalesce(ia.current_revenue, 0) - iff(prev_activity_type = 'no payment', 0, coalesce(ia.prev_revenue, prev_revenue_2mth, 0)) as revenue_diff
    from
        contract_initial_activity as ia
        left join first_month_by_contract as fmbc
            on fmbc.contract_id = ia.contract_id
        left join first_month_by_org as fmbo
            on fmbo.organization_id = ia.organization_id
),

contract_churn as (
    select
        analysed_month,
        contract_id,
        case
            when is_contract_first_month = true and is_org_first_month = true then 'new'
            when is_contract_first_month = true and is_org_first_month = false then 'upsell'
            when (revenue_diff = 0 or revenue_diff_local = 0) and curr_revenue_stream is not null and prev_activity_type in ('new', 'active') then 'flat'
            when revenue_diff < 0 and init_activity_type = 'active' then 'price down'
            when revenue_diff > 0 and init_activity_type = 'active' then 'price up'
            when init_activity_type = 'new' and prev_activity_type = 'at risk' and (revenue_diff = 0 or revenue_diff_local = 0) then 'return flat'
            when init_activity_type = 'new' and prev_activity_type = 'at risk' and revenue_diff > 0 then 'return price up'
            when init_activity_type = 'new' and prev_activity_type = 'at risk' and revenue_diff < 0 then 'return price down'
            when init_activity_type = 'new' and prev_activity_type = 'no payment' and (revenue_diff = 0) then 'saved flat'
            when init_activity_type = 'new' and prev_activity_type = 'no payment' and revenue_diff > 0 then 'saved price up'
            when init_activity_type = 'new' and prev_activity_type = 'no payment' and revenue_diff < 0 then 'saved price down'
            else init_activity_type
        end as contract_activity_type,
        contract_type,
        contract_type_group,
        contract_country,
        coalesce(curr_revenue_stream, prev_revenue_stream) is not null and coalesce(current_revenue, prev_revenue) = 0 as is_contract_free,
        case
            when revenue_diff > 0 and prev_activity_type in ('new', 'active') and prev_revenue = 0 then true
            when revenue_diff > 0 and init_activity_type = 'new' and prev_activity_type = 'at risk' and prev_revenue_2mth = 0 then true
            when revenue_diff > 0 and init_activity_type = 'new' and prev_activity_type = 'no payment' and prev_revenue_2mth = 0 then true
            else false
        end as is_discount_end,
        contract_first_month,
        is_contract_first_month,
        iff(date_trunc(month, contract_completed_at) <= analysed_month, contract_completed_at, null) as contract_completed_at,
        is_contract_completed_month,
        is_contract_completed,
        contract_status,
        case
            when is_contract_completed = true and contract_status in ('user_cancelled', 'cancelled') then 'terminated by client/contractor'
            when is_contract_completed = true and contract_status = 'completed' then 'contract ended'
        end as contract_end_type,
        contract_activity_type in ('saved flat', 'saved price up', 'saved price down') as is_contract_saved,
        organization_id,
        org_first_month,
        is_org_first_month,
        curr_revenue_stream as revenue_stream,
        curr_currency as local_currency,

        iff(contract_activity_type not in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_expected,
        iff(contract_activity_type in ('new', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_new,
        iff(contract_activity_type in ('upsell'), 1, 0) as contracts_upsell,
        iff(contract_activity_type in ('price up', 'return price up'), 1, 0) as contracts_price_up,
        iff(contract_activity_type in ('flat', 'return flat'), 1, 0) as contracts_flat,
        iff(contract_activity_type in ('price down', 'return price down'), 1, 0) as contracts_price_down,
        iff(contract_activity_type in ('at risk'), 1, 0) as contracts_at_risk,
        iff(contract_activity_type in ('no payment'), 1, 0) as contracts_no_payment,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 1, null) as contracts_new_inclusive,
        iff(contract_activity_type in ('return flat', 'return price up', 'return price down'), 1, null) as contracts_returning,
        iff(contract_activity_type not in ('at risk', 'no payment'), 1, 0) as contracts_realized,
        iff(contract_activity_type not in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_retained,

        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue, prev_revenue_2mth, 0)) as mrr_expected,
        iff(contract_activity_type in ('new', 'saved flat', 'saved price up', 'saved price down'), revenue_diff, null) as mrr_new,
        iff(contract_activity_type in ('upsell'), revenue_diff, null) as mrr_upsell,
        iff(contract_activity_type in ('price up', 'return price up'), revenue_diff, null) as mrr_price_up,
        iff(contract_activity_type in ('flat', 'return flat'), revenue_diff, null) as mrr_flat,
        iff(contract_activity_type in ('price down', 'return price down'), revenue_diff, null) as mrr_price_down,
        iff(contract_activity_type in ('at risk'), revenue_diff, null) as mrr_at_risk,
        iff(contract_activity_type in ('no payment'), revenue_diff, null) as mrr_no_payment,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), revenue_diff, null) as mrr_new_inclusive,
        iff(contract_activity_type in ('return flat', 'return price up', 'return price down'), current_revenue, null) as mrr_returning,
        iff(contract_activity_type in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue, prev_revenue_2mth, 0)) as mrr_retained,
        coalesce(current_revenue, 0) as mrr_realized,
        revenue_diff as mrr_diff

    from contract_initial_activity_with_lag
    where
        analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
        and organization_id is not null
),

organization_aggregate_main as (
    select
        organization_id,
        is_org_first_month,
        analysed_month,
        sum(mrr_at_risk) as mrr_at_risk,
        sum(mrr_expected) as mrr_expected,
        sum(mrr_diff) as mrr_diff,
        sum(mrr_realized) as mrr_realized,
        sum(mrr_no_payment) as mrr_no_payment,
        sum(mrr_flat) as mrr_flat,
        sum(mrr_new_inclusive) as mrr_new_inclusive,
        sum(mrr_returning) as mrr_returning,
        sum(contracts_expected) as contracts_expected,
        sum(contracts_realized) as contracts_realized,
        sum(contracts_at_risk) as contracts_at_risk,
        sum(contracts_new_inclusive) as contracts_new_inclusive,
        sum(contracts_upsell) as contracts_upsell,
        sum(contracts_returning) as contracts_returning
    from contract_churn
    group by 1, 2, 3
),

organization_churn as (
    select
        organization_id,
        is_org_first_month,
        analysed_month,
        case
            when is_org_first_month = true then 'new'
            when contracts_realized = 0 and abs(contracts_at_risk) > 0 then 'at risk'
            when contracts_realized = 0 and abs(contracts_at_risk) = 0 then 'churn'
            when contracts_realized > 0
                and contracts_expected > 0
                and ((ifnull(contracts_new_inclusive, 0) + ifnull(contracts_returning, 0)) = contracts_realized)
                and lag(contracts_realized) over (partition by organization_id order by analysed_month) = 0 then 'return after risk'
            when is_org_first_month = false and contracts_expected = 0 and ifnull(contracts_new_inclusive, 0) = contracts_realized then 'return after churn'
            when (mrr_realized + (ifnull(mrr_flat, 0) * -1)) - mrr_expected between -1 and 1 then 'flat' -- use between boundary due to rounding
            when mrr_realized > mrr_expected then 'growth'
            when mrr_realized < mrr_expected then 'contraction'
        end as organization_activity_type,
        iff(organization_activity_type not in ('new', 'return after churn'), 1, 0) as orgs_expected,
        iff(organization_activity_type in ('new', 'return after churn'), 1, 0) as orgs_new,
        iff(organization_activity_type in ('growth'), 1, 0) as orgs_growth,
        iff(organization_activity_type in ('flat'), 1, 0) as orgs_flat,
        iff(organization_activity_type in ('contraction'), 1, 0) as orgs_contraction,
        iff(organization_activity_type in ('at risk'), 1, 0) as orgs_at_risk,
        iff(organization_activity_type in ('return after risk'), 1, 0) as orgs_return,
        iff(organization_activity_type in ('churn'), 1, 0) as orgs_churned,
        iff(organization_activity_type not in ('new', 'return after churn', 'churn'), 1, 0) as orgs_retained,
        iff(organization_activity_type not in ('churn'), 1, 0) as orgs_active,
        case when organization_activity_type = 'return after churn' then lag(analysed_month) over (partition by organization_id order by analysed_month asc) end as prev_org_churn_month
    from organization_aggregate_main
),

organization_latest_months as (
    select
        organization_id,
        max(analysed_month) as latest_org_month,
        max(iff(organization_activity_type = 'churn', analysed_month, null)) as latest_org_churn_month
    from organization_churn
    group by 1
),

organization_is_latest_churn as (
    select
        organization_id,
        organization_activity_type = 'churn' as is_org_latest_churn
    from
        organization_churn
    where analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
    qualify row_number() over(partition by organization_id order by analysed_month desc) = 1
),

final as (
    select
        c.analysed_month,
        c.contract_id,
        c.contract_activity_type,
        o.organization_activity_type,
        case
            when o.organization_activity_type = 'churn' and ((olm.latest_org_churn_month != c.analysed_month) or olc.is_org_latest_churn = false) then false
            when o.organization_activity_type = 'churn' and olm.latest_org_churn_month = c.analysed_month and olc.is_org_latest_churn = true then true
        end as is_org_churn_final,
        c.contract_type,
        c.contract_type_group,
        c.contract_country,
        c.is_contract_free,
        c.is_discount_end,
        c.contract_first_month,
        c.is_contract_first_month,
        c.contract_completed_at,
        c.is_contract_completed_month,
        c.is_contract_completed,
        c.contract_status,
        c.contract_end_type,
        c.is_contract_saved,
        c.organization_id,
        c.org_first_month,
        c.is_org_first_month,
        o.prev_org_churn_month,
        c.revenue_stream,
        c.local_currency,
        c.contracts_expected,
        c.contracts_new,
        c.contracts_upsell,
        c.contracts_price_up,
        c.contracts_flat,
        c.contracts_price_down,
        c.contracts_at_risk,
        c.contracts_no_payment,
        c.contracts_realized,
        c.contracts_retained,
        c.mrr_expected,
        c.mrr_new,
        c.mrr_upsell,
        c.mrr_price_up,
        c.mrr_flat,
        c.mrr_price_down,
        c.mrr_at_risk,
        c.mrr_no_payment,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        o.orgs_expected,
        o.orgs_new,
        o.orgs_growth,
        o.orgs_flat,
        o.orgs_contraction,
        o.orgs_at_risk,
        o.orgs_return,
        o.orgs_churned,
        o.orgs_retained,
        o.orgs_active
    from
        contract_churn as c
        left join organization_churn as o
            on c.organization_id = o.organization_id
            and c.analysed_month = o.analysed_month
        left join organization_latest_months as olm
            on c.organization_id = olm.organization_id
        left join organization_is_latest_churn as olc
            on c.organization_id = olc.organization_id
)

select *
from final
