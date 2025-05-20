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
        revenue_stream_id,
        team_id,
        organization_id,
        type,
        currency,
        amount_usd,
        amount_in_local_currency,
        fx_rate,
        revenue_date,
        sales_revenue_date
    from {{ source('google_sheets', 'revenues_manual_input') }}
)

select * from final
