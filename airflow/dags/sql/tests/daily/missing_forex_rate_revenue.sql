/****************************************************************

@Piotr @Anthony @Leo
Revenue rows with null amounts.

****************************************************************/

select
    revenue_date,
    revenue_stream_id,
    revenue_in_local_currency,
    currency,
    fx_rate,
    revenue_in_usd,
    invoice_id,
    contract_id,
    profile_id,
    team_id,
    organization_id
from analytics.dbt_revenue.fact_revenues
where revenue_in_usd is null
