{{
  config(
    materialized = 'table',
    schema = 'success',
    tags = ['hourly']
  )
}}

with main_data as ( -- main revenue data grouped by month
    select
        date_trunc('month', r.sales_revenue_date) as mth,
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
        {{ ref('fact_revenues_base') }} r
        join {{ ref('int_revenue_stream') }} rs
            on rs.revenue_stream_id = r.revenue_stream_id
        join {{ ref('stg_public__contract') }} c
            on r.contract_id = c.contract_id
    where
        rs.revenue_stream_id in (5, 9, 28, 34)
        and r.contract_id is not null
    group by 1, 2, 3, 4, 5, 6, 7, 8
),

with_prev_activity as ( -- modeling 2 months in the future to label risk and no payment for missing revenues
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
        main_data prev
        left join main_data curr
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
        main_data prev
        left join main_data curr
            on curr.mth = prev.mth + interval '2 month'
            and curr.organization_id = prev.organization_id
            and curr.contract_id = prev.contract_id
    where curr.organization_id is null -- filters for only churned
),

new_orgs as ( -- account for contracts first month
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
        main_data curr
        left join main_data prev
            on prev.mth = curr.mth - interval '1 month'
            and prev.organization_id = curr.organization_id
            and prev.contract_id = curr.contract_id
    where prev.organization_id is null -- filters for only new
    group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
),

initial_activity as ( -- create union for activity (including risk, churn, and new)
    select *
    from with_prev_activity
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
    from new_orgs
),

first_month_by_contract as (
    select
        contract_id,
        min(analysed_month) as contract_first_month
    from initial_activity
    group by 1
),

initial_activity_with_stats as ( -- perform lags for previous values
    select
        ia.analysed_month,
        ia.organization_id,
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
        initial_activity ia
        left join first_month_by_contract fmbc
            on fmbc.contract_id = ia.contract_id
),

final as (
    select
        analysed_month,
        contract_id,
        case
            when is_contract_first_month = true then 'new'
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
        curr_revenue_stream as revenue_stream,
        curr_currency as local_currency,
        iff(contract_activity_type not in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_expected,
        iff(contract_activity_type not in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 1, 0) as contracts_retained,
        iff(contract_activity_type in ('new', 'upsell', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue, prev_revenue_2mth, 0)) as mrr_expected,
        iff(contract_activity_type in ('at risk'), revenue_diff, null) as mrr_at_risk,
        iff(contract_activity_type in ('new', 'upsell', 'no payment', 'saved flat', 'saved price up', 'saved price down'), 0, coalesce(prev_revenue, prev_revenue_2mth, 0)) as mrr_retained,
        coalesce(current_revenue, 0) as mrr_realized,
        revenue_diff as mrr_diff,
        iff(contract_activity_type not in ('no payment'), 1, 0) as contracts_active,
        lag(mrr_expected) over (partition by contract_id order by analysed_month) as mrr_expected_lag,
        lag(mrr_realized) over (partition by contract_id order by analysed_month) as mrr_realized_lag,
        lag(mrr_at_risk) over (partition by contract_id order by analysed_month) as mrr_at_risk_lag

    from initial_activity_with_stats
    where
        analysed_month not in (date_trunc('month', current_timestamp()) + interval '1 month', date_trunc('month', current_timestamp()) + interval '2 months')
        and organization_id is not null
)

select *
from final
