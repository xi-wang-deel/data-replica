-- stg_front_deel__contact_handle.sql

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.contact_id,
        {{ dbt_utils.generate_surrogate_key(['a.contact_id', 'a.handle']) }} as unique_key,

        -- Strings
        a.handle as contact_account,
        a.source as contact_account_source,

        -- Numerics
        a.index as contact_account_index,

        -- Booleans

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'contact_handle') }} as a
)

select *
from final
where fivetran_deleted = false
