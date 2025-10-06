-- stg_front_deel__teammate

{{ config(
    materialized = 'view',
    schema = 'front',
    tags = ['front'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        a.id as teammate_id,

        -- Strings
        a.email as teammate_email,
        a.username as teammate_username,
        a.first_name as teammate_first_name,
        a.last_name as teammate_last_name,

        -- Numerics

        -- Booleans
        a.is_admin as is_teammate_admin,
        a.is_available as is_teammate_available,

        -- Dates

        -- Timestamps
        a._fivetran_synced as fivetran_synced,
        a._fivetran_deleted as fivetran_deleted

        -- Semi-structured data

    from {{ source('front_deel', 'teammate') }} as a
)

select *
from final
where fivetran_deleted = false
