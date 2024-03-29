--int_activation_revenue_contributors.sql
{{
  config(
    materialized = 'table',
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with dim_date as (
    select distinct date_trunc('month', date)::date as date_month
    from {{ ref('dim_date') }}
),

revenue as (
    select distinct
        date_trunc('month', revenue_date)::date as revenue_month,
        contract_id,
        revenue_stream_id
    from {{ ref('fact_revenues_base') }}
    where revenue_in_usd > 0
),

revenue_dates as (
    select
        contract_id,
        revenue_stream_id,
        min(revenue_month)::date as min_revenue_month,
        dateadd(month, +1, max(revenue_month))::date as max_revenue_month --adding one extra month because of the deactivation logic
    from revenue
    group by 1, 2
),

--the spine here is conecting the dim_date with revenue dates, so will create
--one line per month during the whole period that the contract generates revenue defined at revenue_dates CTE
--so we can have visibility of the whole journey of the contract in terms of revenue
spine as (
    select
        d.date_month,
        r.revenue_stream_id,
        r.contract_id
    from dim_date as d
        left join revenue_dates as r
            on d.date_month between r.min_revenue_month and r.max_revenue_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['s.date_month','s.contract_id', 's.revenue_stream_id']) }}
            as revenue_activation_key,
        s.date_month,
        s.contract_id,
        s.revenue_stream_id,
        coalesce(r.contract_id, false) as is_revenue_contributor,
        --lag to bring the previous month status regarding revenue contributor
        coalesce(lag(is_revenue_contributor, 1) over (partition by s.contract_id, s.revenue_stream_id order by s.date_month asc), false)
            as previous_revenue_cont,
        --lead to bring the next month status regarding revenue contributor
        coalesce(lead(is_revenue_contributor, 1) over (partition by s.contract_id, s.revenue_stream_id order by s.date_month asc), false)
            as next_revenue_cont,
        --if the contract is a revenue contributor on the actual month and not in the previous,
        -- it will classify the contract as activated revenue contributor for the actual month
        coalesce(
            previous_revenue_cont = false
            and is_revenue_contributor = true, false
        ) as is_activated,
        --if the contract is not a revenue contributor on the actual month and not in the previous,
        -- it will classify the contract as deactivated revenue contributor for the actual month
        coalesce(
            previous_revenue_cont = true
            and is_revenue_contributor = false, false
        ) as is_deactivated



    from
        spine as s
        left join revenue as r
            on
                s.contract_id = r.contract_id
                and s.revenue_stream_id = r.revenue_stream_id
                and s.date_month = r.revenue_month

)

select * from final
