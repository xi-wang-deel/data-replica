
with date_spine as (
    select
        *
    from analytics.utils.dim_date
    where date between '2023-01-01' and current_date
),
     actuals as (
         select
             forecast_type,
             forecast_date::date as date,
             currency,
             sum(fact_amount_usd) as target_fact,


         from dev_analytics.treasury.fx_forecast_ic_payment
         where 1=1
           -- and forecast_type_aggregated = 'deposit'
           and forecast_date >= '2023-01-01'
           and direction = 'OUTGOING'
           and currency in ('USD', 'EUR', 'GBP', 'AUD')
         group by all
         order by 2 asc
     ),
due_payments as (
    select
        due_payment_reference_date as date,
        agg_column,
        sum(count_contract_due_next_day) as count_contract_due_next_day,
        avg(avg_payment_due_next_day) as avg_payment_due_next_day

    from dev_analytics.treasury.ic_forecast_model_input_due_payment_agg
    where agg_type = 'payout_currency'
        and agg_column = 'USD'
        and due_payment_reference_date >= '2023-01-01'
        and due_payment_reference_date <= dateadd('month', 1, current_date)
    group by all
)
select
    currency,
    forecast_type as forecast_type,
    date_spine.date,
    target_fact,
    due_payments.count_contract_due_next_day,
    due_payments.avg_payment_due_next_day

from date_spine
left join actuals on actuals.date=date_spine.date
left join due_payments on due_payments.date=date_spine.date and due_payments.agg_column=actuals.currency and actuals.forecast_type='ic_payout'
where currency is not null
  and currency = 'USD'
order by date;