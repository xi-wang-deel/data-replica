-- rev_contractual_rev

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'invoice_id']) }} as unique_key,
        null as line_item_id,
        transaction_id,
        invoice_id,
        null as contract_id,
        organization_id,
        case
            when contract_id = -214 then 11
            when contract_id = -215 then 7
        end as revenue_stream_id,

        -- Strings
        currency,
        null as line_item_type,
        status as invoice_status,
        payment_method,

        -- Numbers
        conversion_rate as fx_rate,
        amount as amount_in_local_currency,
        amount_usd as revenue_in_usd,

        -- Timestamps
        created_at::date as revenue_date,
        created_at as revenue_date_ts,
        created_at::date as sales_revenue_date

    from
        {{ ref('int_child_invoices') }}
    where
        (
            (status = 'processing' and paid_at is not null)
            or is_paid = true
        )
        and contract_id in (-215, -214)

)

select * from final
