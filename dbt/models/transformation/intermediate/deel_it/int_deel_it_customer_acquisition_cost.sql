-- int_deel_it_customer_acquisition_cost

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with spend as (

    select
        date_month,
        'GBP' as acquisition_spend_currency,
        sum(amount_gbp) as sum_acquisition_spend
    from {{ ref('monthly_acquisition_spend') }}
    where acquisition_spend_currency = 'GBP'
    group by
        date_month,
        acquisition_spend_currency


),

acquisitions as (

    select
        date_trunc(month, close_date) as date_month,
        count(*) as deals_won
    from {{ ref('int_deel_it_opportunities') }}
    where stage = 'Won'
    group by
        date_trunc(month, close_date)

),

cac as (

    select
        spend.date_month,
        spend.acquisition_spend_currency as blended_cac_currency,
        spend.sum_acquisition_spend,
        acquisitions.deals_won,
        -1 * (
            spend.sum_acquisition_spend
            / acquisitions.deals_won
        ) as blended_cac_amount
    from spend
        left join acquisitions
            on spend.date_month = acquisitions.date_month

),

final as (

    select
        date_month,
        blended_cac_currency,
        sum_acquisition_spend,
        deals_won,
        blended_cac_amount
    from cac

)

select * from final
