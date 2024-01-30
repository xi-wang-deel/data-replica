-- stg_zendesk_support_deel__groups.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        g.id as group_id,

        -- Strings
        g.name,
        g.url,
        iff(g._fivetran_deleted = true, 'deleted', 'active') as group_status,
        gc.group_category,
        gc.group_subcategory,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        g.created_at,
        g.updated_at

        -- Semi-structured data

    /*from {{ source('zendesk_support', 'group') }}*/
    from raw.zendesk_support."GROUP" as g ---jinja for group fails so we use this
        left join {{ ref('zendesk_manual_mappings__groups_snapshot') }} as gc
            on g.id = gc.group_id
    where gc.dbt_valid_to is null

)

select *
from final
