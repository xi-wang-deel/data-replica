-- stg_fivetran_deel__usage_cost.sql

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
        amount,

        -- Booleans

        -- Dates
        measured_month,

        -- Timestamp
        _fivetran_synced as synced_at

        -- Semi-structured data

    from {{ source('fivetran_log', 'usage_cost') }}
)

select *
from final
