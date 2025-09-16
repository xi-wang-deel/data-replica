-- product_admin_tags.sql

{{ config(
    materialized = 'table',
    schema = 'platform',
    tags = ['hourly', 'product', 'tags']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['et.id', 'et.profile_id', 't.id']) }} as unique_key,
        et.id,
        t.id as tag_id,
        et.profile_id,
        et.contract_id,
        et.organization_id,
        et.legal_entity_id,
        et.creator_id,

        -- Strings
        t.name as tag_name,
        t.description as tag_description,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        et.created_at as tag_assigned_at,
        t.created_at as tag_created_at

        -- Semi-structured data

    from {{ ref('stg_deel_public__entity_tags') }} as et
        full outer join {{ ref('stg_deel_public__tags') }} as t
            on et.tag_id = t.id -- outer join as there might be created tags which were not used still and we want to capture them as well
    where et.deleted_at is null
)

select *
from final
