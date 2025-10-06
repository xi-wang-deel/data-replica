-- stg_google_sheets_deel__manual_margins_fintech_monthly

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['month','amount_usd','transaction_type','sub_type','provider','type','description']) }} as unique_key,
        nullif(tms_transaction_id, '')::number as transaction_id,
        -- Strings
        transaction_type,
        sub_type,
        provider,
        type,
        description,
        currency,
        -- Numerics
        nullif(amount_usd, '')::number as amount_usd,
        -- Booleans
        nullif(is_updated, '')::boolean as is_updated,
        -- Dates
        month,
        -- Timestamps
        inserted_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from {{ source('google_sheets_inhouse_ingestion', 'manual_margins_fintech_monthly') }}
    where nullif(is_updated, '')::boolean = false
)

select *
from final
