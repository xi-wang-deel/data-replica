/****************************************************************

@Piotr @Anthony @Leo
Invoices with missing conversion rates even after applying
Fixer day rates directly.

****************************************************************/

with cte_currency as(
    select distinct to_currency
    from raw.api.forex_rates
    where conversion_date >= '01/01/2020'
)

select
    d.date,
    c.to_currency
from
    analytics.dbt.dim_date d
    cross join cte_currency c
where
    d.date between '01/01/2020' and current_date
    and not exists (select 1 from raw.api.forex_rates where to_currency = c.to_currency and conversion_date::date = d.date)
order by 1;