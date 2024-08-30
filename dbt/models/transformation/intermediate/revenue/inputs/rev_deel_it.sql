-- stg_hofy_s3__revenues.sql

{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['revenue', 'daily']
  )
}}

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
