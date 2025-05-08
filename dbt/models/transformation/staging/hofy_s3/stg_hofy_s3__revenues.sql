-- stg_hofy_s3__revenues.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'rpt_revenues') }}

),

renamed as (

    select
        "invoice_id" as invoice_id,
        "organization_id" as hofy_organization_id,
        "revenue_stream_id" as revenue_stream_id,
        "business_unit" as business_unit,
        "new_revenue_type" as new_revenue_type,
        "primary_product_code" as primary_product_code,
        split_part("reporting_date"::string, ' ', 1)::date as reporting_date,
        "has_overlap_at_deel_invoices" as has_overlap_at_deel_invoices,
        "revenue_usd" as revenue_usd
    from source

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'hofy_organization_id', 'revenue_stream_id', 'reporting_date', 'new_revenue_type']) }}
            as unique_key,
        hofy_organization_id,
        revenue_stream_id,
        invoice_id,

        -- strings
        'it' as type,
        'USD' as currency,
        business_unit,
        new_revenue_type,
        primary_product_code,

        -- numerics
        1 as fx_rate,
        revenue_usd,

        -- booleans
        has_overlap_at_deel_invoices,

        -- dates
        reporting_date

        -- timestamps
        -- Semi-structured data
    from renamed
)

select * from final
