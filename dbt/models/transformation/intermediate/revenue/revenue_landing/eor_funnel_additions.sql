--eor_funnel_additions.yml
{{
  config(
    materialized = 'view',
    schema = 'revenue',
    tags = ['daily']
)
}}

with funnel_contracts as (
    select

        -- dates
        current_date as reporting_date,
        date_trunc(month, reporting_date) as reporting_month,
        last_day(reporting_month) as reporting_month_ld,

        -- contract details
        contract_id,
        eor_contract_id,
        management_fee_usd,
        eor_management_commission,
        exclusivity_end,
        case
            -- no charge for exclusivity
            when exclusivity_end >= reporting_month then 0

            -- charge for all other scenarios
            else management_fee_usd * eor_management_commission
        end as estimate_revenue,
        1 as estimate_contract_count,

        -- funnel step and signature dates
        status,
        created_at,
        eor_signed_sow_at as deel_sign_sow_at,
        client_signed_at as client_sign_sow_at,
        additional_information_reviewed_at,
        worker_signed_at as employee_sign_ea_at,
        eor_signed_ea_at as deel_countersign_ea_at,
        start_date as actual_start_date

    from {{ ref('int_eor_contracts') }}

    where
        not is_internal
        and not is_fully_countersigned
        and status not in ('cancelled', 'user_cancelled', 'rejected', 'completed')
        and date_trunc(month, actual_start_date) = date_trunc(month, current_date)
),

funnel_contracts_enriched as (
/*
Assign every contract to a funnel step.
This simplifies the view of the funnel to just a series of consecutive steps.
*/
    select
        *,

        greatest_ignore_nulls(
            created_at,
            client_sign_sow_at,
            additional_information_reviewed_at,
            employee_sign_ea_at,
            deel_countersign_ea_at)
            as latest_signature,

        -- steps are based on funnel described in EOR Monthly Development
        case
            when latest_signature = deel_countersign_ea_at then 'fully_countersigned'
            when latest_signature = employee_sign_ea_at then 'step4'
            when latest_signature = additional_information_reviewed_at then 'step3'
            when latest_signature = client_sign_sow_at then 'step2'
            when latest_signature = created_at then 'step1'
        end as funnel_step,
        case
            when latest_signature = employee_sign_ea_at then datediff(day, employee_sign_ea_at, reporting_date)
            when latest_signature = additional_information_reviewed_at then datediff(day, additional_information_reviewed_at, reporting_date)
            when latest_signature = client_sign_sow_at then datediff(day, client_sign_sow_at, reporting_date)
            when latest_signature = created_at then datediff(day, created_at, reporting_date)
        end as days_in_step

    from funnel_contracts
),

expected_funnel_additions as (
/*
Between today and the end of the month, we still expect contracts to enter our funnel, but haven't been created yet.
Based on a least-squares analysis, the dollar value of how many contracts will enter the funnel and has a close date
in the same month is equal to $950 * days remaining in the month.
We should revisit/track the $950 and adjust as necessary.
*/
    select
        dd.date as reporting_date,
        dr.date as expected_addition_date, --used to calculate the number of remaining days left in the month, BASED ON when the contracts will enter the funnel, which is a date in a future
        -999 as contract_id,
        0 as days_in_step,
        datediff(day, expected_addition_date, last_day(reporting_date)) as days_remaining,
        days_remaining * 950 as estimate_revenue,
        estimate_revenue / 599 as estimate_contract_count

    from {{ ref('int_date') }} as dd
        -- for each day, there has to be a row for every remaining day in the month
        left join {{ ref('int_date') }} as dr
            on
                reporting_date <= expected_addition_date
                and expected_addition_date <= last_day(reporting_date)

    where reporting_date = current_date
-- and dayofweek(expected_addition_date) between 1 and 5 --only add to funnel on weekdays
),

union_sources as (
/*
need to join together funnel data and expected funnel additions
*/
    select
        reporting_date,
        reporting_date as expected_addition_date,
        contract_id,
        actual_start_date,
        funnel_step,
        days_in_step,
        estimate_revenue,
        estimate_contract_count,
        'funnel' as forecast_source,
        'funnel_' || funnel_step as contract_forecast_classification
    from funnel_contracts_enriched

    union all

    select
        reporting_date,
        expected_addition_date,
        contract_id,
        last_day(reporting_date) as actual_start_date,
        'step1' as funnel_step,
        days_in_step,
        estimate_revenue,
        estimate_contract_count,
        'expected_additions' as forecast_source,
        forecast_source as contract_forecast_classification
    from expected_funnel_additions
),

funnel_rates as (
/*
load curves
*/
    select
        day,
        funnel_step,
        probability
    from {{ ref('revenue_landing_eor_funnel_rates') }}
),

rate_calculations as (
/*
calculate step probability and remaining_steps probability
*/
    select
        union_sources.*,
        datediff(day, union_sources.expected_addition_date, last_day(union_sources.reporting_date)) as days_remaining,
        /*
        step probability section
        based on Kaplan-Meier estimator
        Y = number of days already spent alive in step
        X = number of additional days
        S(Y+X)/S(Y) = conditional probability that the contract will survive a further X days, given it has already spent Y days alive
        1-(S(Y+X)/S(Y)) = (S(Y) - S(Y+X))/S(Y) = contract will be signed within X days, given it has already spent Y days alive
        */
        coalesce(sy.probability, 0) as sy_rate,
        coalesce(sypx.probability, 0) as sypx_rate,
        div0(sy_rate - sypx_rate, sy_rate) as funnel_step_rate,
        /*
        remaining steps probability
        */
        case
            when union_sources.funnel_step = 'step1' then 'step2_to_remaining'
            when union_sources.funnel_step = 'step2' then 'step3_to_remaining'
            when union_sources.funnel_step = 'step3' then 'step4_to_remaining'
        end as remaining_steps_lookup,
        coalesce(remaining_days_rate.probability, 1) as remaining_stages_rate,
        funnel_step_rate * remaining_stages_rate as countersign_probability

    from union_sources

        left join funnel_rates as sy
            on
                union_sources.funnel_step = sy.funnel_step
                and union_sources.days_in_step = sy.day
        left join funnel_rates as sypx
            on
                union_sources.funnel_step = sypx.funnel_step
                and union_sources.days_in_step + days_remaining = sypx.day
        left join funnel_rates as remaining_days_rate
            on
                remaining_steps_lookup = remaining_days_rate.funnel_step
                and days_remaining = remaining_days_rate.day
),

final as (
    select
        --days remaining needs to be used on unique key due to the estimative on expected_funnel_additions CTE
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'days_remaining', 'contract_id']) }} as unique_key,
        date_trunc('month', reporting_date) as reporting_month,
        contract_id,
        countersign_probability * estimate_revenue as forecast_revenue
    from rate_calculations
)

select *
from final
