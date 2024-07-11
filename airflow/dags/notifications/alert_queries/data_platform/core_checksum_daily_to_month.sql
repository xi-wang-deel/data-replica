-- describe table analytics.dbt_core.fact_organization_daily
with unioned_sums as (
    select
        'daily' as model,
        sum(contracts_new)::int as contracts_new,
        sum(contracts_ended)::int as contracts_ended,
        sum(terminations_executed)::int as terminations_executed,
        sum(terminations_addressable_executed)::int as terminations_addressable_executed,
        sum(zd_tickets_created)::int as zd_tickets_created,
        sum(csat_reviews_submitted)::int as csat_reviews_submitted,
        sum(csat_reviews_submitted_good)::int as csat_reviews_submitted_good,
        sum(csat_reviews_submitted_bad)::int as csat_reviews_submitted_bad,
        sum(csat_reviews_submitted_neutral)::int as csat_reviews_submitted_neutral,
        sum(invoices_paid)::int as invoices_paid,
        sum(invoice_paid_amount_usd)::int as invoice_paid_amount_usd,
        sum(gmv_amount_usd)::int as gmv_amount_usd,
        sum(gmv_paid_amount_usd)::int as gmv_paid_amount_usd,
        sum(gmv_processing_amount_usd)::int as gmv_processing_amount_usd,
        sum(gmv_pending_amount_usd)::int as gmv_pending_amount_usd,
        sum(gmv_open_amount_usd)::int as gmv_open_amount_usd,
        sum(saas_revenue_usd)::int as saas_revenue_usd,
        sum(service_revenue_usd)::int as service_revenue_usd,
        sum(revenue_usd)::int as revenue_usd,
        sum(arr_usd)::int as arr_usd
    from analytics.dbt_core.fact_organization_daily
    where reporting_date < date_trunc(month, current_date)
    group by 1

    union all

    select
        'monthly' as model,
        sum(contracts_new)::int as contracts_new,
        sum(contracts_ended)::int as contracts_ended,
        sum(terminations_executed)::int as terminations_executed,
        sum(terminations_addressable_executed)::int as terminations_addressable_executed,
        sum(zd_tickets_created)::int as zd_tickets_created,
        sum(csat_reviews_submitted)::int as csat_reviews_submitted,
        sum(csat_reviews_submitted_good)::int as csat_reviews_submitted_good,
        sum(csat_reviews_submitted_bad)::int as csat_reviews_submitted_bad,
        sum(csat_reviews_submitted_neutral)::int as csat_reviews_submitted_neutral,
        sum(invoices_paid)::int as invoices_paid,
        sum(invoice_paid_amount_usd)::int as invoice_paid_amount_usd,
        sum(gmv_amount_usd)::int as gmv_amount_usd,
        sum(gmv_paid_amount_usd)::int as gmv_paid_amount_usd,
        sum(gmv_processing_amount_usd)::int as gmv_processing_amount_usd,
        sum(gmv_pending_amount_usd)::int as gmv_pending_amount_usd,
        sum(gmv_open_amount_usd)::int as gmv_open_amount_usd,
        sum(saas_revenue_usd)::int as saas_revenue_usd,
        sum(service_revenue_usd)::int as service_revenue_usd,
        sum(revenue_usd)::int as revenue_usd,
        sum(arr_usd)::int as arr_usd

    from analytics.dbt_core.fact_organization_monthly
    where reporting_month < date_trunc(month, current_date)
    group by 1
),

unpivot as (
    select
    *
    from
        unioned_sums
    unpivot (
        value for field in (

            contracts_new,
            contracts_ended,
            terminations_executed,
            terminations_addressable_executed,
            zd_tickets_created,
            csat_reviews_submitted,
            csat_reviews_submitted_good,
            csat_reviews_submitted_bad,
            csat_reviews_submitted_neutral,
            invoices_paid,
            invoice_paid_amount_usd,
            gmv_amount_usd,
            gmv_paid_amount_usd,
            gmv_processing_amount_usd,
            gmv_pending_amount_usd,
            gmv_open_amount_usd,
            saas_revenue_usd,
            service_revenue_usd,
            revenue_usd,
            arr_usd

      )
    ) as unpvt
),

pivoted as (
    select
        field,
        "'daily'" as daily,
        "'monthly'" as monthly
    from unpivot
    pivot(sum(value)
      for model in (
        'daily',
        'monthly')
      )
    order by field
)

select
    field,
    daily,
    monthly,
    coalesce(daily,0) - coalesce(monthly,0) as diff
from pivoted
where abs(diff) > 0
