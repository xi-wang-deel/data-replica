--stg_deel_revenue__revenue_service_entries.sql
{{
  config(
    materialized = 'view',
    schema = 'deel_revenue',
    tags = ['hourly', 'revenue'],
    enabled = false
  )
}}


with final as (
    select
        -- Timestamps
        case
            when recognition_type = 'FINANCE' then recognition_date
        end as finance_recognition_date,
        case
            when recognition_type = 'SALES' then recognition_date
        end as sales_recognition_date,
        created_at,

        -- IDs
        id as revenue_entry_id,
        revenue_stream_id,
        idempotency_key as revenue_key,

        -- Strings
        currency,
        recognition_type,

        -- Numerics
        amount as revenue_in_local_currency,
        usd_amount as revenue_in_usd,

        -- Booleans

        --JSON
        metadata['organizationId'] as organization_id,
        metadata['contractId'] as contract_id,
        metadata['invoiceId'] as invoice_id,
        metadata['teamId'] as team_id,
        metadata['profileId'] as profile_id,
        metadata['transactionId'] as transaction_id


    from {{ source('deel_revenue', 'revenue_entries') }}
    where _fivetran_deleted = false
)

select *
from final
