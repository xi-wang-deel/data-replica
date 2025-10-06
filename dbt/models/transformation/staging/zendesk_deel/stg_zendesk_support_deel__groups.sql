-- stg_zendesk_support_deel__groups.sql

{{ config(
    materialized = 'table',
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
        gc.ops_department,
        gc.group_category,
        gc.group_subcategory,
        gc.operational_unit,
        case
            when gc.level in ('1', '2')
                then 'L' || gc.level
            else gc.level
        end as group_level,
        gc.poc as group_poc,
        gc.description as group_description,
        lower(replace(gc.group_subcategory, ' ', '_')) as group_subcategory_lower,
        lower(replace(gc.group_category, ' ', '_')) as group_category_lower,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        g.created_at::timestamp_tz as created_at,
        g.updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'group') }} as g
        left join {{ ref('zendesk_manual_mappings__groups_snapshot') }} as gc
            on g.id = gc.group_id
    where gc.dbt_valid_to is null

)

select *
from final
