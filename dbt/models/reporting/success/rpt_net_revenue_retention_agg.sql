-- rpt_net_revenue_retention_agg.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with org_revenue_by_month as ( -- gather MRR revenue per org by month -- label non attributed revenue as non_attributed_revenue
    select
        coalesce(r.organization_id::text, 'non_attributed_revenue') as organization_id,
        date_trunc(month, r.revenue_date) as analysed_month,
        round(sum(r.revenue_in_usd), 2) as mrr_in_usd
    from {{ ref('fact_revenues_base') }} r
        left join {{ ref('int_revenue_stream') }} rs
            on r.revenue_stream_id = rs.revenue_stream_id
        left join {{ ref('stg_deel_public__contract') }} c
            on r.contract_id = c.contract_id
    where
        rs.is_mrr = true
    group by 1,2
),

start_end_dates as ( -- get first and last month so we can create a base with all months needed
    select
        organization_id,
        min(analysed_month) as start_date,
        max(analysed_month) as end_date_natural,
        max(analysed_month) + interval '12 months' as end_date_custom
    from org_revenue_by_month
    group by 1
),

dim_date_month as ( -- truncate dim date by month - need dim date to have future months on churned orgs (we need to have all months present that could contribute to denominator)
    select distinct date_trunc(month, date) as month
    from {{ ref ('dim_date') }}
),

org_nrr_base as ( -- create base table with all months needed per org
    select
        dd.*,
        sed.*
    from dim_date_month dd
        left join start_end_dates sed
            on dd.month >= sed.start_date
            and dd.month <= sed.end_date_custom
    where
        sed.organization_id is not null
        and dd.month <= date_trunc(month, current_date)

),

nrr_org_month as ( -- bring in the revenue data to the base mapping table
    select
        ce.month as analysed_month,
        ce.organization_id,
        cl.mrr_in_usd
    from
        org_nrr_base ce
        left join org_revenue_by_month cl
            on cl.organization_id = ce.organization_id
            and cl.analysed_month = ce.month
),

nrr_org_month_w_lag as ( -- use lag function to isolate value from 2/11 months prior - then multiply to make a quarter/year expected. Then per organization we get a running sum for every 3 and 12 rows.
    select
        *,
        lag(mrr_in_usd, 2, null) over (partition by organization_id order by analysed_month) * 3 as mrr_expected_quarter,
        lag(mrr_in_usd, 11, null) over (partition by organization_id order by analysed_month) * 12 as mrr_expected_year,
        sum(mrr_in_usd) over (partition by organization_id order by analysed_month rows between 2 preceding and current row) as mrr_realized_quarter,
        sum(mrr_in_usd) over (partition by organization_id order by analysed_month rows between 11 preceding and current row) as mrr_realized_year
    from nrr_org_month
),

lag_cleaned as ( -- only output realized amount for cases where we have expected
    select
        analysed_month,
        organization_id,
        mrr_in_usd,
        mrr_expected_quarter,
        iff(mrr_expected_quarter is not null, mrr_realized_quarter, null) as mrr_realized_quarter,
        mrr_expected_year,
        iff(mrr_expected_year is not null, mrr_realized_year, null) as mrr_realized_year
    from nrr_org_month_w_lag
),

final as (
    select
        {{ dbt_utils.surrogate_key(['lc.analysed_month', 'lc.organization_id']) }} as unique_key,
        lc.analysed_month,
        lc.organization_id,
        lc.mrr_in_usd,
        lc.mrr_expected_quarter,
        lc.mrr_expected_year,
        lc.mrr_realized_quarter,
        lc.mrr_realized_year
    from
        lag_cleaned lc
)

select *
from final
