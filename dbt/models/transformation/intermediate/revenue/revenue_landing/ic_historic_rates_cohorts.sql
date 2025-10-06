--ic_historic_rates_cohorts.sql
{{ config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with counts as ( -- Gets the total number of contracts into their cohort classification and wether or not they generated revenue in the given month
    select
        revenue_month,
        new_revenue_stream,
        datediff('month', revenue_month, date_trunc('month', current_date)) as months_ago,

        count(distinct iff(has_m0_revenue, contract_id, null)) as revenue_contracts,
        count(distinct iff(has_m0_revenue and (not has_revenue_before), contract_id, null)) as new_contracts,

        count(distinct iff(has_m3_revenue and has_m2_revenue and has_m1_revenue and has_m0_revenue, contract_id, null)) as y3y2y1_yes,
        count(distinct iff(has_m3_revenue and has_m2_revenue and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as y3y2y1_no,

        count(distinct iff((not has_m3_revenue) and has_m2_revenue and has_m1_revenue and has_m0_revenue, contract_id, null)) as n3y2y1_yes,
        count(distinct iff((not has_m3_revenue) and has_m2_revenue and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as n3y2y1_no,

        count(distinct iff(has_m2_revenue and (not has_m1_revenue) and has_m0_revenue, contract_id, null)) as y2n1_yes,
        count(distinct iff(has_m2_revenue and (not has_m1_revenue) and (not has_m0_revenue), contract_id, null)) as y2n1_no,

        count(distinct iff(has_m3_revenue and (not has_m2_revenue) and (not has_m1_revenue) and has_m0_revenue, contract_id, null)) as y3n2n1_yes,
        count(distinct iff(has_m3_revenue and (not has_m2_revenue) and (not has_m1_revenue) and (not has_m0_revenue), contract_id, null))
            as y3n2n1_no,

        count(distinct iff((not has_m2_revenue) and has_m1_revenue and has_m0_revenue, contract_id, null)) as n2y1_yes,
        count(distinct iff((not has_m2_revenue) and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as n2y1_no,

        count(
            distinct iff(
                has_revenue_before and (not has_m3_revenue) and (not has_m2_revenue) and (not has_m1_revenue) and has_m0_revenue,
                contract_id,
                null
            )
        ) as n3n2n1_yes,
        count(
            distinct iff(
                has_revenue_before and (not has_m3_revenue) and (not has_m2_revenue) and (not has_m1_revenue) and (not has_m0_revenue),
                contract_id,
                null
            )
        ) as n3n2n1_no

    from {{ ref('ic_revenue_windows') }}
    where new_revenue_stream = 'Contractor Monthly Fee'
    group by 1, 2

    union all

    select
        revenue_month,
        new_revenue_stream,
        datediff('month', revenue_month, date_trunc('month', current_date)) as months_ago,

        count(distinct iff(has_m0_revenue, contract_id, null)) as revenue_contracts,
        count(distinct iff(has_m0_revenue and (not has_revenue_before), contract_id, null)) as new_contracts,

        count(distinct iff(has_m3_revenue and has_m2_revenue and has_m1_revenue and has_m0_revenue, contract_id, null)) as y3y2y1_yes,
        count(distinct iff(has_m3_revenue and has_m2_revenue and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as y3y2y1_no,

        count(distinct iff((not has_m3_revenue) and has_m2_revenue and has_m1_revenue and has_m0_revenue, contract_id, null)) as n3y2y1_yes,
        count(distinct iff((not has_m3_revenue) and has_m2_revenue and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as n3y2y1_no,

        count(distinct iff(has_m2_revenue and (not has_m1_revenue) and has_m0_revenue, contract_id, null)) as y2n1_yes,
        count(distinct iff(has_m2_revenue and (not has_m1_revenue) and (not has_m0_revenue), contract_id, null)) as y2n1_no,

        count(distinct iff(has_m3_revenue and (not has_m2_revenue) and (not has_m1_revenue) and has_m0_revenue, contract_id, null)) as y3n2n1_yes,
        count(distinct iff(has_m3_revenue and (not has_m2_revenue) and (not has_m1_revenue) and (not has_m0_revenue), contract_id, null))
            as y3n2n1_no,

        count(distinct iff((not has_m2_revenue) and has_m1_revenue and has_m0_revenue, contract_id, null)) as n2y1_yes,
        count(distinct iff((not has_m2_revenue) and has_m1_revenue and (not has_m0_revenue), contract_id, null)) as n2y1_no,

        count(
            distinct iff(
                has_revenue_before and (not has_m3_revenue) and (not has_m2_revenue) and (not has_m1_revenue) and has_m0_revenue,
                contract_id,
                null
            )
        ) as n3n2n1_yes,
        count(
            distinct iff(
                has_revenue_before and (not has_m3_revenue) and (not has_m2_revenue) and (not has_m1_revenue) and (not has_m0_revenue),
                contract_id,
                null
            )
        ) as n3n2n1_no

    from {{ ref('ic_revenue_windows') }}
    where new_revenue_stream = 'Deel Shield Monthly Fee'
    group by 1, 2
),

monthly_ratios as ( -- Calculates the contract retention ratios monthly by taking the previous 3 months
    select
        revenue_month,
        new_revenue_stream,
        div0(
            sum(new_contracts) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(revenue_contracts) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding), 0
            )
        ) as perc_new_contracts,
        --3 consecutive months with revenue cohort
        div0(
            sum(y3y2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(y3y2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(y3y2y1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as y3y2y1,
        --2 last consecutive months with revenue cohort,
        div0(
            sum(n3y2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(n3y2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(n3y2y1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as n3y2y1,
        --revenue last month
        div0(
            sum(n2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(n2y1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(n2y1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as n2y1,
        --no revenue last month but with revenue on the previous month
        div0(
            sum(y2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(y2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(y2n1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as y2n1,
        --revenue 3 months ago, no revenues on the last 2 consecutive months
        div0(
            sum(y3n2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(y3n2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(y3n2n1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as y3n2n1,
        --no revenue on the 3 last consecutive months
        div0(
            sum(n3n2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
            nullif(
                sum(n3n2n1_yes) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding)
                + sum(n3n2n1_no) over (partition by new_revenue_stream order by revenue_month asc rows between 4 preceding and 1 preceding),
                0
            )
        ) as n3n2n1

    from counts
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['revenue_month', 'new_revenue_stream']) }} as unique_key
from monthly_ratios
