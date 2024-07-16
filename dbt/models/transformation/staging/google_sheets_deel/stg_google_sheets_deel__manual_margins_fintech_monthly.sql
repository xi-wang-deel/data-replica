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
        tms_transaction_id as transaction_id,
        -- Strings
        transaction_type,
        sub_type,
        provider,
        type,
        description,
        currency,
        -- Numerics
        amount_usd,
        -- Booleans
        is_updated,
        -- Dates
        month,
        -- Timestamps
        _fivetran_synced
        -- Semi-structured data
    from {{ source('google_sheets', 'manual_margins_fintech_monthly') }}
    where is_updated = false
)

select *
from final
