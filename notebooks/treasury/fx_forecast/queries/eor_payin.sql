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


         from dev_analytics.treasury.fx_forecast_eor
         where 1=1
           and forecast_date >= '2023-01-01'
           and direction = 'INCOMING'
           and currency in ('USD', 'EUR', 'GBP', 'AUD')
         group by all
         order by 2 asc
     )
select
    currency,
    forecast_type as forecast_type,
    date_spine.date,
    target_fact

from date_spine
left join actuals on actuals.date=date_spine.date
where currency is not null
  and currency = 'USD'
order by date;