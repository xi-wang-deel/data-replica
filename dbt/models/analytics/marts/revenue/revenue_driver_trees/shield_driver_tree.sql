-- shield_driver_tree.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_driver_tree',
    tags = ['hourly', 'revenue'],
) }}

with shield_revenue_input as (
    select
        fr.contract_id,
        date_trunc('month', fr.revenue_date) as analysed_mth,
        avg(fr.fx_rate) as fx_rate,
        round(sum(fr.revenue_in_usd)) as revenue_in_usd
    from {{ ref('fact_revenues') }} as fr
    where
        fr.revenue_stream_id in (5) -- deel shield revenue stream
        and fr.contract_id is not null
    group by 1, 2
),

previous_and_next_revenue as (
    select
        contract_id,
        analysed_mth,
        case
            when lag(analysed_mth) over (partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
                then lag(revenue_in_usd) over (partition by contract_id order by analysed_mth)
        end as previous_revenue,
        revenue_in_usd,
        case
            when lead(analysed_mth) over (partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
                then lead(revenue_in_usd) over (partition by contract_id order by analysed_mth)
        end as next_revenue,

        case
            when lag(analysed_mth) over (partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
                then lag(fx_rate) over (partition by contract_id order by analysed_mth)
        end as previous_fx_rate,
        fx_rate,
        case
            when lead(analysed_mth) over (partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
                then lead(fx_rate) over (partition by contract_id order by analysed_mth)
        end as next_fx_rate
    from shield_revenue_input
    order by 2
),

final_q as (
    select
        contract_id,
        analysed_mth,
        previous_revenue,
        revenue_in_usd,
        next_revenue,

        previous_fx_rate,
        fx_rate,
        next_fx_rate
    from previous_and_next_revenue

    union

    select
        contract_id,
        analysed_mth + interval '1 month' as analysed_mth,
        revenue_in_usd as previous_revenue,
        next_revenue as revenue_in_usd,
        -1 as next_revenue,

        fx_rate as previous_fx_rate,
        next_fx_rate as fx_rate,
        -1 as next_fx_rate
    from previous_and_next_revenue
    where next_revenue is null
    order by 1, 2
),

payment_cycle_input as (
    select
        contract_id,
        to_char(created_at, 'YYYY-MM') as mth,
        count(*) as count_payment_cycles
    from {{ ref('fact_payment_cycle') }}
    where status = 'paid'
    group by 1, 2
),

off_cycle_input as (
    select
        contract_id,
        to_char(created_at, 'YYYY-MM') as mth,
        count(*) as count_off_cycles
    from {{ ref('stg_deel_public__off_cycles') }}
    where status = 'paid'
    group by 1, 2
)

select
    {{ dbt_utils.generate_surrogate_key(['fq.analysed_mth', 'fc.contract_id']) }} as unique_key,
    to_char(fq.analysed_mth, 'YYYY-MM') as mth_to_analyse,
    fc.contract_id,
    case
        when
            fq.revenue_in_usd = 0
            and fq.previous_revenue is not null
            and fq.previous_revenue > 0 then '1) Negative'

        when
            fq.revenue_in_usd is null
            and fq.previous_revenue is not null
            and fq.previous_revenue > 0 then '1) Negative'

        when fq.revenue_in_usd < fq.previous_revenue then '1) Negative'

        when
            fq.revenue_in_usd is not null
            and fq.revenue_in_usd > 0
            and fq.previous_revenue = 0 then '2) Positive'

        when
            fq.revenue_in_usd is not null
            and fq.revenue_in_usd > 0
            and fq.previous_revenue is null then '2) Positive'

        when fq.revenue_in_usd > fq.previous_revenue then '2) Positive'

        when fq.revenue_in_usd = fq.previous_revenue then '3) The same'

        when
            fq.revenue_in_usd is null
            or fq.revenue_in_usd = 0
            and fq.previous_revenue = 0
            or fq.previous_revenue is null then '3) The same'

    end as level_1,
    case
        when
            fq.revenue_in_usd is null
            and fq.previous_revenue is not null then '1.1) No payment'

        when
            fq.revenue_in_usd = 0
            and fq.previous_revenue is not null then '1.2) PAYG contractors with no work submitted'

        when
            fq.revenue_in_usd < fq.previous_revenue
            and fq.fx_rate >= fq.previous_fx_rate then '1.3) Work submitted amount decreased'

        when
            fq.revenue_in_usd < fq.previous_revenue
            and fq.fx_rate < fq.previous_fx_rate then '1.4) Work submitted amount decreased and FX down'

        when
            fq.revenue_in_usd is not null
            and fq.previous_revenue is null then '2.1) New contracts'

        when
            fq.revenue_in_usd > fq.previous_revenue
            and fq.fx_rate <= fq.previous_fx_rate then '2.2) Work submitted amount increased'

        when
            fq.revenue_in_usd > fq.previous_revenue
            and fq.fx_rate > fq.previous_fx_rate then '2.3) Work submitted amount increased and FX up'

        when fq.revenue_in_usd = fq.previous_revenue then '3) The same'
    end as level_2,
    case
        when level_2 = '1.1) No payment' and fc.actual_end_date is not null and fc.status in ('completed') then '1.1.1) Contract ended'
        when
            level_2 = '1.1) No payment' and fc.actual_end_date is not null and fc.status in ('user_cancelled', 'cancelled')
            then '1.1.2) Client or contractor cancelled contract'
        when
            level_2 = '1.1) No payment' and fc.actual_end_date is null and pci.contract_id is null and oci.contract_id is null
            then '1.1.3) No work submitted'
        when
            level_2 = '1.1) No payment' and fc.actual_end_date is null and fc.status in ('cancelled', 'user_cancelled')
            then '1.1.4) Contract ended before start'
        when level_2 = '1.1) No payment' then '1.1.5) Unknown'
    end as level_3,
    1 as count_number_of_contracts,
    coalesce(fq.previous_revenue, 0) as prev_revenue,
    coalesce(fq.revenue_in_usd, 0) as revenue,
    revenue - prev_revenue as revenue_impact,

    fq.fx_rate,
    fq.previous_fx_rate
from final_q as fq
    inner join {{ ref('int_contracts') }} as fc
        on fq.contract_id = fc.contract_id
    left join payment_cycle_input as pci
        on
            fc.contract_id = pci.contract_id
            and pci.mth = to_char(fq.analysed_mth, 'YYYY-MM')
    left join off_cycle_input as oci
        on
            fc.contract_id = oci.contract_id
            and oci.mth = to_char(fq.analysed_mth, 'YYYY-MM')
where
    fq.analysed_mth < date_trunc('month', current_date())
