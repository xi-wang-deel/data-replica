--int_high_growth_monthly_activity.sql
{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with int_date as (
    select distinct date_trunc(month, date) as date
    --getting periods in months to create a date spine
    from {{ ref('int_date') }}
    where date <= current_date
),

revenue_monthly as (
    --getting mrr monthly by org on the last two months
    select
        date_trunc('month', fr.revenue_date) as revenue_month,
        do.organization_id,
        do.name as organization_name,
        sum(fr.mrr_in_usd) as mrr_usd
    from {{ ref('fact_revenues_base') }} as fr
        inner join {{ ref('base_organization') }} as do
            on fr.organization_id = do.organization_id
    where
        revenue_month between date_trunc('month', dateadd('month', -24, current_date)) and date_trunc('month', dateadd('month', -1, current_date)) -- only look at complete months in the two last years
        and coalesce(organization_name, 'unknown') != 'deel hq' -- exclude deel
    group by all
),

revenue_periods as (
    --creating the revenue periods with the first and last month that a company generated revenue
    select
        organization_id,
        min(revenue_month) as start_month,
        max(revenue_month) as end_month
    from revenue_monthly
    group by 1
),

revenue_spine as (
    --connecting the dates with the revenue period and revenue mrr to create a date spine for the orgs
    select
        d.date as rev_month,
        r.organization_id,
        r.organization_name,
        sum(r.mrr_usd) as mrr_usd
    from
        int_date as d
        left join revenue_periods as rp
            on d.date between rp.start_month and rp.end_month
        left join revenue_monthly as r
            on
                d.date = r.revenue_month
                and rp.organization_id = r.organization_id
    group by all
),

revenue_windows as (
    select
        --connecting the revenue aggregated on the last 3, 6 and 12 months
        rev_month,
        organization_id,
        organization_name,
        mrr_usd,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 2 preceding and current row) as revenue_last_3m,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 5 preceding and 3 preceding) as revenue_previous_3m,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 5 preceding and current row) as revenue_last_6m,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 11 preceding and 6 preceding) as revenue_previous_6m,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 11 preceding and current row) as revenue_last_12m,
        sum(mrr_usd)
            over (partition by organization_id order by rev_month rows between 23 preceding and 12 preceding) as revenue_previous_12m
    from revenue_spine
    group by 1, 2, 3, 4

)
,
historical_segments as (
    select distinct
        --connecting with the gainsight segments historically
        organization_id_num_gc as organization_id,
        partition_date,
        lower(csm_client_segment_gc) as csm_client_segment
    from
        {{ ref('stg_gainsight_deel__company_history') }}

    where
        partition_date = date_trunc('month', partition_date) -- only retrieve segment on the first day of the month
),

segments_end_of_last_month as (
    select distinct
        --connecting with the gainsight most recent segment
        organization_id_num_gc as organization_id,
        partition_date,
        lower(csm_client_segment_gc) as csm_client_segment

    from
        {{ ref('stg_gainsight_deel__company_history') }}

    where
        partition_date = dateadd('day', -1, date_trunc('month', current_date)) -- only retrieve segment on the last day of the last month
),

aggregated_revenue_data as (
    --connecting revenue with their given segment
    select
        rd.rev_month,
        rd.organization_id,
        rd.organization_name,
        hs_3.csm_client_segment as csm_client_segment_3m,
        hs_6.csm_client_segment as csm_client_segment_6m,
        hs_12.csm_client_segment as csm_client_segment_12m,
        selm.csm_client_segment as csm_client_segment_end_last_month,
        rd.revenue_last_3m,
        rd.revenue_previous_3m,
        rd.revenue_last_6m,
        rd.revenue_previous_6m,
        rd.revenue_last_12m,
        rd.revenue_previous_12m
    from
        revenue_windows as rd
        left join historical_segments as hs_3
            on
                rd.organization_id = hs_3.organization_id
                and date_trunc('month', dateadd('month', -3, rd.rev_month)) = hs_3.partition_date -- we want to consider the segment at the beginning of the reporting timeframe (first day of the month, 3 months ago)
        left join historical_segments as hs_6
            on
                rd.organization_id = hs_6.organization_id
                and date_trunc('month', dateadd('month', -6, rd.rev_month)) = hs_6.partition_date -- we want to consider the segment at the beginning of the reporting period (first day of the month, 6 months ago)
        left join historical_segments as hs_12
            on
                rd.organization_id = hs_12.organization_id
                and date_trunc('month', dateadd('month', -12, rd.rev_month)) = hs_12.partition_date -- we want to consider the segment at the beginning of the reporting period (first day of the month, 12 months ago)
        left join segments_end_of_last_month as selm
            on rd.organization_id = selm.organization_id -- we want to consider the segment at the end of the reporting timeframe (emd of last month)
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['rev_month', 'organization_id']) }} as unique_key,
        rev_month as activity_month,
        -- IDs --
        organization_id,
        -- Strings --
        organization_name,
        csm_client_segment_3m,
        csm_client_segment_6m,
        csm_client_segment_12m,
        csm_client_segment_end_last_month,
        -- Numeric --
        revenue_last_3m,
        revenue_previous_3m,
        revenue_last_6m,
        revenue_previous_6m,
        revenue_last_12m,
        revenue_previous_12m,
        div0null((revenue_last_3m - revenue_previous_3m), revenue_previous_3m) as growth_rate_3m,
        div0null((revenue_last_6m - revenue_previous_6m), revenue_previous_6m) as growth_rate_6m,
        div0null((revenue_last_12m - revenue_previous_12m), revenue_previous_12m) as growth_rate_12m,
        -- Booleans --
        case
            when csm_client_segment_3m = 'smb l3' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_3m = 'smb - pooled scale' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_3m = 'smb - scale' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_3m = 'smb l2' and growth_rate_3m >= 0.21 then true
            when csm_client_segment_3m = 'smb l1' and growth_rate_3m >= 0.32 then true
            when csm_client_segment_3m = 'mm l3' and growth_rate_3m >= 0.16 then true
            when csm_client_segment_3m = 'mm l2' and growth_rate_3m >= 0.18 then true
            when csm_client_segment_3m = 'mm l1' and growth_rate_3m >= 0.21 then true
            when csm_client_segment_3m = 'ent l3' and growth_rate_3m >= 0.22 then true
            when csm_client_segment_3m = 'ent l2' and growth_rate_3m >= 0.26 then true
            when csm_client_segment_3m = 'ent l1' and growth_rate_3m >= 0.28 then true
            else false
        end as is_high_growth_client_3m_based_on_initial_segment,
        case
            when csm_client_segment_end_last_month = 'smb l3' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - pooled scale' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - scale' and growth_rate_3m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb l2' and growth_rate_3m >= 0.21 then true
            when csm_client_segment_end_last_month = 'smb l1' and growth_rate_3m >= 0.32 then true
            when csm_client_segment_end_last_month = 'mm l3' and growth_rate_3m >= 0.16 then true
            when csm_client_segment_end_last_month = 'mm l2' and growth_rate_3m >= 0.18 then true
            when csm_client_segment_end_last_month = 'mm l1' and growth_rate_3m >= 0.21 then true
            when csm_client_segment_end_last_month = 'ent l3' and growth_rate_3m >= 0.22 then true
            when csm_client_segment_end_last_month = 'ent l2' and growth_rate_3m >= 0.26 then true
            when csm_client_segment_end_last_month = 'ent l1' and growth_rate_3m >= 0.28 then true
            else false
        end as is_high_growth_client_3m_based_on_final_segment,
        -- thresholds for the 6 months reporting timeframe still need to be defined
        case
            when csm_client_segment_6m = 'smb l3' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_6m = 'smb - pooled scale' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_6m = 'smb - scale' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_6m = 'smb l2' and growth_rate_6m >= 0.21 then true
            when csm_client_segment_6m = 'smb l1' and growth_rate_6m >= 0.32 then true
            when csm_client_segment_6m = 'mm l3' and growth_rate_6m >= 0.16 then true
            when csm_client_segment_6m = 'mm l2' and growth_rate_6m >= 0.18 then true
            when csm_client_segment_6m = 'mm l1' and growth_rate_6m >= 0.21 then true
            when csm_client_segment_6m = 'ent l3' and growth_rate_6m >= 0.22 then true
            when csm_client_segment_6m = 'ent l2' and growth_rate_6m >= 0.26 then true
            when csm_client_segment_6m = 'ent l1' and growth_rate_6m >= 0.28 then true
            else false
        end as is_high_growth_client_6m_based_on_initial_segment,
        case
            when csm_client_segment_end_last_month = 'smb l3' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - pooled scale' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - scale' and growth_rate_6m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb l2' and growth_rate_6m >= 0.21 then true
            when csm_client_segment_end_last_month = 'smb l1' and growth_rate_6m >= 0.32 then true
            when csm_client_segment_end_last_month = 'mm l3' and growth_rate_6m >= 0.16 then true
            when csm_client_segment_end_last_month = 'mm l2' and growth_rate_6m >= 0.18 then true
            when csm_client_segment_end_last_month = 'mm l1' and growth_rate_6m >= 0.21 then true
            when csm_client_segment_end_last_month = 'ent l3' and growth_rate_6m >= 0.22 then true
            when csm_client_segment_end_last_month = 'ent l2' and growth_rate_6m >= 0.26 then true
            when csm_client_segment_end_last_month = 'ent l1' and growth_rate_6m >= 0.28 then true
            else false
        end as is_high_growth_client_6m_based_on_final_segment,
        -- thresholds for the 12 months reporting timeframe still need to be defined
        case
            when csm_client_segment_12m = 'smb l3' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_12m = 'smb - pooled scale' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_12m = 'smb - scale' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_12m = 'smb l2' and growth_rate_12m >= 0.21 then true
            when csm_client_segment_12m = 'smb l1' and growth_rate_12m >= 0.32 then true
            when csm_client_segment_12m = 'mm l3' and growth_rate_12m >= 0.16 then true
            when csm_client_segment_12m = 'mm l2' and growth_rate_12m >= 0.18 then true
            when csm_client_segment_12m = 'mm l1' and growth_rate_12m >= 0.21 then true
            when csm_client_segment_12m = 'ent l3' and growth_rate_12m >= 0.22 then true
            when csm_client_segment_12m = 'ent l2' and growth_rate_12m >= 0.26 then true
            when csm_client_segment_12m = 'ent l1' and growth_rate_12m >= 0.28 then true
            else false
        end as is_high_growth_client_12m_based_on_initial_segment,
        case
            when csm_client_segment_end_last_month = 'smb l3' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - pooled scale' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb - scale' and growth_rate_12m >= 0.15 then true
            when csm_client_segment_end_last_month = 'smb l2' and growth_rate_12m >= 0.21 then true
            when csm_client_segment_end_last_month = 'smb l1' and growth_rate_12m >= 0.32 then true
            when csm_client_segment_end_last_month = 'mm l3' and growth_rate_12m >= 0.16 then true
            when csm_client_segment_end_last_month = 'mm l2' and growth_rate_12m >= 0.18 then true
            when csm_client_segment_end_last_month = 'mm l1' and growth_rate_12m >= 0.21 then true
            when csm_client_segment_end_last_month = 'ent l3' and growth_rate_12m >= 0.22 then true
            when csm_client_segment_end_last_month = 'ent l2' and growth_rate_12m >= 0.26 then true
            when csm_client_segment_end_last_month = 'ent l1' and growth_rate_12m >= 0.28 then true
            else false
        end as is_high_growth_client_12m_based_on_final_segment

    from
        aggregated_revenue_data

    where
        revenue_last_3m > 1000 -- minimum revenue threshold to be considered in the analysis (to prevent skewed results due to high volatility associated with lower revenue)
)

select *
from final
