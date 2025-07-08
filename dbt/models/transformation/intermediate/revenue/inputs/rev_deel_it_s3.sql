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
        unique_key,
        hofy_organization_id,
        revenue_stream_id,
        reporting_date,
        revenue_usd,
        type,
        currency,
        fx_rate
    from {{ ref('stg_hofy_s3__revenues') }}
    where reporting_date > date('2024-07-23')  -- Hofy acquisition date
        and has_overlap_at_deel_invoices = false

),

hofy_organizations as (

    select
        organization_id,
        hofy_organization_id
    from {{ ref('base_hofy_organizations') }}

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
