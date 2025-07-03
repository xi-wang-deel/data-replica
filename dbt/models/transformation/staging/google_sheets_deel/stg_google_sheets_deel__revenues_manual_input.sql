-- stg_google_sheets_deel__revenues_manual_input.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['invoice_id', 'invoice_oid', 'organization_id', 'amount_usd']) }} as unique_key,
        invoice_id,
        invoice_oid,
        nullif(revenue_stream_id, '')::number as revenue_stream_id,
        nullif(team_id, '')::number as team_id,
        nullif(organization_id, '')::number as organization_id,
        type,
        currency,
        nullif(trim(replace(replace(replace(amount_usd, '$', ''), ',', ''), ' ', '')), '-')::float as amount_usd,
        nullif(trim(replace(replace(replace(amount_in_local_currency, '$', ''), ',', ''), ' ', '')), '-')::float as amount_in_local_currency,
        nullif(replace(fx_rate, ',', ''), '')::float as fx_rate,
        date(revenue_date) as revenue_date,
        date(sales_revenue_date) as sales_revenue_date
    from {{ source('google_sheets_inhouse_ingestion', 'revenues_manual_input') }}
)

select * from final
