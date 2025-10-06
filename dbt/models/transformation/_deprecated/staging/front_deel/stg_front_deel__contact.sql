-- stg_front_deel__contact

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.id as contact_id,

        -- Strings
        a.name as contact_name,
        a.description as contact_description,
        a.avatar_url as contact_avatar_url,

        -- Numerics

        -- Booleans
        a.is_spammer as is_contact_a_spammer,

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'contact') }} as a
)

select *
from final
where fivetran_deleted = false
