-- stg_fivetran_deel__credits_used.sql

{{
  config(
    materialized = 'view',
    schema = 'fivetran_deel',
    tags = ['fivetran']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['destination_id' , 'measured_month']) }} as unique_key,

        -- Strings
        destination_id,

        -- Numerics
        credits_consumed,

        -- Booleans

        -- Dates
        measured_month,

        -- Timestamp
        _fivetran_synced as synced_at

    from {{ source('fivetran_log', 'credits_used') }}
)

select *
from final
