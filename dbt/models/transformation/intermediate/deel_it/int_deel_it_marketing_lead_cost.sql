-- int_deel_it_marketing_lead_cost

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
        sum(amount_gbp) as sum_marketing_spend
    from {{ ref('monthly_acquisition_spend') }}
    where
        acquisition_spend_currency = 'GBP'
        and spend_channel = 'Marketing'
    group by
        date_month,
        acquisition_spend_currency

),

marketing_leads as (

    select
        date_trunc(month, created_date) as date_month,
        count(*) as count_marketing_leads
    from {{ ref('int_deel_it_leads') }}
    where
        customer_acquisition_channel_l1 = 'Inbound'
        and status != 'Disqualified'
    group by
        date_trunc(month, created_date)

),

mql_cost as (

    select
        spend.date_month,
        spend.acquisition_spend_currency as mql_cost_currency,
        spend.sum_marketing_spend,
        marketing_leads.count_marketing_leads,
        -1 * (
            spend.sum_marketing_spend
            / marketing_leads.count_marketing_leads
        ) as mql_cost_amount
    from spend
        left join marketing_leads
            on spend.date_month = marketing_leads.date_month

),

final as (

    select
        date_month,
        mql_cost_currency,
        sum_marketing_spend,
        count_marketing_leads,
        mql_cost_amount
    from mql_cost

)

select * from final
