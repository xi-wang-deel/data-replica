-- rev_deel_it_s3.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['revenue', 'daily']
  )
}}
/*
Fetch the Hofy revenue. We explicitly only include revenue from AFTER the
23th July 2024 as this was the date the Hofy acquisition was completed.
Revenue from before this date is not included in core revenue reporting.
*/
with revenue as (

    select
        invoice_entry_id_generated as unique_key,
        organization_id as hofy_organization_id,
        revenue_stream_id,
        revenue_date as reporting_date,
        revenue_usd,
        invoice_entry_type as type,
        price_currency as currency,
        exchange_rate_from_local_currency_to_usd as fx_rate
    from {{ ref('int_deel_it_invoice_entries') }}
    where
        reporting_date > date('2024-07-23')  -- Hofy acquisition date
        and has_overlap_at_deel_invoices = false
        and (is_deel = false or is_deel is null)
        and (
            partner_organization_id != '13e45ed4-7b25-429f-bdda-5245914655eb'
            or partner_organization_id is null -- this condition is required to explicitly include rows that have a NULL partner ID.
        )
),

hofy_organizations as (

    select
        organization_id,
        hofy_organization_id
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}

),

final as (

    select
        revenue.unique_key,
        revenue.revenue_stream_id,
        hofy_organizations.organization_id,
        revenue.reporting_date as revenue_date,
        revenue.revenue_usd as revenue_in_usd,
        revenue.type,
        revenue.currency,
        revenue.fx_rate
    from revenue
        left join hofy_organizations
            on
                revenue.hofy_organization_id
                = hofy_organizations.hofy_organization_id

)

select * from final
