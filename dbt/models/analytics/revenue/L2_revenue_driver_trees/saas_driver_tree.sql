{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue_driver_tree",
    tags = ["hourly", "revenue"],
) }}

with saas_revenue_input as (
    select
           fr.contract_id,
           date_trunc('month', fr.revenue_date) as analysed_mth,
           round(sum(fr.revenue_in_usd)) as revenue_in_usd
    from {{ ref('fact_revenues') }} fr
    where
        fr.revenue_stream_id in (28)
        and fr.contract_id is not null
    group by 1,2
),

previous_and_next_revenue as (
    select
        contract_id,
        analysed_mth,
        case
           when lag(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
               then lag(revenue_in_usd) over(partition by contract_id order by analysed_mth)
        end as previous_revenue,
        revenue_in_usd,
        case
           when lead(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
               then lead(revenue_in_usd) over(partition by contract_id order by analysed_mth)
        end as next_revenue
    from saas_revenue_input
    order by 2
),

final_q as (
    select
        contract_id,
        analysed_mth,
        previous_revenue,
        revenue_in_usd,
        next_revenue
    from previous_and_next_revenue

    union

    select
        contract_id,
        analysed_mth + interval '1 month' as analysed_mth,
        revenue_in_usd as previous_revenue,
        next_revenue as revenue_in_usd,
        -1 as next_revenue
    from previous_and_next_revenue
    where next_revenue is null
    order by 1,2
),

payment_cycle_input as (
    select
        contract_id,
        to_char(created_at, 'YYYY-MM') as mth,
        count(*) as count_payment_cycles
    from {{ ref('fact_payment_cycle') }}
    where status = 'paid'
    group by 1,2
),

off_cycle_input as (
    select
        contract_id,
        to_char(created_at, 'YYYY-MM') as mth,
        count(*) as count_off_cycles
    from {{ active_snapshot('eor_off_cycles_snapshot') }}
    where status = 'paid'
    group by 1,2
)

select
    to_char(fq.analysed_mth, 'YYYY-MM') as mth_to_analyse,
    case
        when fq.revenue_in_usd is null and fq.previous_revenue is not null then '1) Negative'
        when fq.revenue_in_usd < fq.previous_revenue then '1) Negative'
        when fq.revenue_in_usd is not null and fq.previous_revenue is null then '2) Positive'
        when fq.revenue_in_usd > fq.previous_revenue then '2) Positive'
        when fq.revenue_in_usd = fq.previous_revenue then '3) The same'
    end as level_1,
    case
        when fq.revenue_in_usd is null and fq.previous_revenue is not null then '1.1) No payment'
        when fq.revenue_in_usd < fq.previous_revenue then '1.2) Pricing down'
        when fq.revenue_in_usd is not null and fq.previous_revenue is null then '2.1) New contracts'
        when fq.revenue_in_usd > fq.previous_revenue then '2.2) Pricing up'
        when fq.revenue_in_usd = fq.previous_revenue then '3) The same'
    end as level_2,
    case
        when level_2 = '1.1) No payment' and fc.completed_at is not null and fc.status in ('completed') then '1.1.1) Contract ended'
        when level_2 = '1.1) No payment' and fc.completed_at is not null and fc.status in ('user_cancelled') then '1.1.2) Contractor resigned'
        when level_2 = '1.1) No payment' and fc.completed_at is not null and fc.status in ('cancelled') then '1.1.3) Client terminated a contract'
        when level_2 = '1.1) No payment' and fc.completed_at is null and pci.contract_id is null and oci.contract_id is null then '1.1.4) No work submitted'
        when level_2 = '1.1) No payment' and fc.completed_at is null and fc.status in ('cancelled', 'user_cancelled') then '1.1.5) Contract ended before start'
        when level_2 = '1.1) No payment' then '1.1.6) Unknown'
    end as level_3,
    {{ dbt_utils.surrogate_key(['mth_to_analyse', 'level_1', 'level_2', 'level_3']) }} as pkey,
    count(*) as count_number_of_contracts,
    count(*) / sum(count(*)) over(partition by mth_to_analyse) as pct_of_contracts,
    avg(coalesce(fq.previous_revenue,0)) as avg_previous_revenue,
    avg(coalesce(fq.revenue_in_usd,0)) as avg_revenue,
    round((avg_revenue - avg_previous_revenue) * count_number_of_contracts) as revenue_impact
from final_q fq
join {{ ref('fact_contracts') }} fc
    on fc.contract_id = fq.contract_id
left join payment_cycle_input pci
    on pci.contract_id = fc.contract_id
        and pci.mth = to_char(fq.analysed_mth, 'YYYY-MM')
left join off_cycle_input oci
    on oci.contract_id = fc.contract_id
        and oci.mth = to_char(fq.analysed_mth, 'YYYY-MM')
where
    fq.analysed_mth < date_trunc('month', current_date())
group by 1,2,3,4
order by 1,2,3,4