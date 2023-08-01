{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue_driver_tree",
    tags = ["hourly", "revenue"],
) }}

with eor_revenue_input as (
    select
           fr.contract_id,
           date_trunc('month', fr.invoice_issued_at) as analysed_mth,
           avg(fr.fx_rate) as fx_rate,
           sum(fr.management_fee) as management_fee,
           round(sum(fr.revenue_amount_usd_latest_rate) + sum(local_collection_fee_usd)) as revenue_in_usd
    from {{ ref('fact_eor_revenues') }} fr
    where
        fr.contract_id is not null
        and (fr.has_management_line_item = true
            or fr.has_local_collection_line_item = true)
    group by 1,2
    order by 1,2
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
        end as next_revenue,

        case
           when lag(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
               then lag(management_fee) over(partition by contract_id order by analysed_mth)
        end as previous_management_fee,
        management_fee,
        case
           when lead(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
               then lead(management_fee) over(partition by contract_id order by analysed_mth)
        end as next_management_fee,

        case
           when lag(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth - interval '1 month'
               then lag(fx_rate) over(partition by contract_id order by analysed_mth)
        end as previous_fx_rate,
        fx_rate,
        case
           when lead(analysed_mth) over(partition by contract_id order by analysed_mth) = analysed_mth + interval '1 month'
               then lead(fx_rate) over(partition by contract_id order by analysed_mth)
        end as next_fx_rate
    from eor_revenue_input
    order by 2
),

unioned_results as (
    select
        contract_id,
        analysed_mth,

        previous_revenue,
        revenue_in_usd,
        next_revenue,

        previous_management_fee,
        management_fee,
        next_management_fee,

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

        management_fee as previous_management_fee,
        next_management_fee as management_fee,
        -1 as next_management_fee,

        fx_rate as previous_fx_rate,
        next_fx_rate as fx_rate,
        -1 as next_fx_rate

    from previous_and_next_revenue
    where next_revenue is null
    order by 1,2
),

final as (
    select
        to_char(fq.analysed_mth, 'YYYY-MM') as mth_to_analyse,
        fc.contract_id,

        case
            when (fq.revenue_in_usd < fq.previous_revenue)
                or (fq.revenue_in_usd is null and fq.previous_revenue is not null) then '1) Negative'
            when (fq.revenue_in_usd > fq.previous_revenue)
                or (fq.revenue_in_usd is not null and fq.previous_revenue is null) then '2) Positive'
            when fq.revenue_in_usd = fq.previous_revenue then '3) The same'
        end as level_1,

        case
        -- Decreases
            when fq.revenue_in_usd is null and fq.previous_revenue is not null then '1.1) No payment'
            when fq.revenue_in_usd < fq.previous_revenue and fq.management_fee = fq.previous_management_fee
                and fq.fx_rate > fq.previous_fx_rate then '1.2) The same pricing - FX down'
            when fq.revenue_in_usd < fq.previous_revenue and fq.management_fee < fq.previous_management_fee then '1.3) Pricing down'
            when fq.revenue_in_usd < fq.previous_revenue and fq.fx_rate > fq.previous_fx_rate then '1.4) FX down'
        -- Increases
            when fq.revenue_in_usd is not null and fq.previous_revenue is null then '2.1) New contracts' -- if a contract comes in after a no payment - is this a returning contract or considered new?
            when fq.revenue_in_usd > fq.previous_revenue and fq.management_fee = fq.previous_management_fee
                and fq.fx_rate < fq.previous_fx_rate then '2.2) The same pricing - FX up'
            when fq.revenue_in_usd > fq.previous_revenue and fq.management_fee > fq.previous_management_fee then '2.3) Pricing up'
            when fq.revenue_in_usd > fq.previous_revenue and fq.fx_rate < fq.previous_fx_rate then '2.4) FX up'
        -- Same
            when fq.revenue_in_usd = fq.previous_revenue then '3) The same'
        end as level_2,

        case
            when level_2 = '1.1) No payment'
                and to_char(term.end_date, 'YYYY-MM') in (to_char(fq.analysed_mth - interval '2 months', 'YYYY-MM'), to_char(fq.analysed_mth - interval '1 month', 'YYYY-MM'), to_char(fq.analysed_mth, 'YYYY-MM'))
                and term.type = 'RESIGNATION'
                then '1.1.1) Resignation'
            when level_2 = '1.1) No payment'
                and to_char(term.end_date, 'YYYY-MM') in (to_char(fq.analysed_mth - interval '2 months', 'YYYY-MM'), to_char(fq.analysed_mth - interval '1 month', 'YYYY-MM'), to_char(fq.analysed_mth, 'YYYY-MM'))
                and term.type = 'TERMINATION'
                then '1.1.2) Termination'
            when level_2 = '1.1) No payment'
                and to_char(fc.completed_at, 'YYYY-MM') in (to_char(fq.analysed_mth - interval '2 months', 'YYYY-MM'), to_char(fq.analysed_mth - interval '1 month', 'YYYY-MM'), to_char(fq.analysed_mth, 'YYYY-MM'))
                then '1.1.3) Contract ended'
            when level_2 = '1.1) No payment'
                and fc.completed_at is not null
                and fc.status in ('user_cancelled') then '1.1.1) Resignation'
            when level_2 = '1.1) No payment'
                and fc.completed_at is not null
                and fc.status in ('cancelled') then '1.1.2) Termination'
            when level_2 = '1.1) No payment'
                and fc.status in ('in_progress', 'processing_payment') then '1.1.5) No invoice issued'
            when level_2 = '1.1) No payment' then '1.1.5) No invoice issued'
        end as level_3,

        1 as count_number_of_contracts,
        coalesce(fq.previous_revenue,0) as prev_revenue,
        coalesce(fq.revenue_in_usd,0) as revenue,
        revenue - prev_revenue as revenue_impact,

        fq.management_fee,
        fq.previous_management_fee,

        fq.fx_rate,
        fq.previous_fx_rate
    from unioned_results fq
        left join {{ ref('fact_contracts') }} fc
            on fc.contract_id = fq.contract_id
        left join {{ ref('fact_eor_contracts') }} ec
            on ec.contract_id = fq.contract_id
        left join {{ ref('eor_termination_flows') }} term
            on term.eor_contract_id = ec.eor_contract_id
                and term.status != 'CANCELLED'
                and term.cancelled_at is null
    where
        fq.analysed_mth <= date_trunc('month', current_date())
)

select *
from final
