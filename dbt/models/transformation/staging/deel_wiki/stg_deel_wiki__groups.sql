-- stg_deel_wiki__groups.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'group_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as group_id,

        -- Strings
        replace(
            replace(
                replace(
                    replace(
                        replace(name, 'Content Manager -', 'CM -'),
                        'Content Managers -', 'CM -'
                    ),
                    'Admin -', 'A -'
                ),
                'Help Center -', 'HC -'
            ),
            'Group -', 'G -'
        ) as group_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        createdat::timestamp_tz as group_created_at,
        updatedat::timestamp_tz as group_updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at,


        -- Semi-structured data
        permissions as group_permissions,
        pagerules as group_page_rules

    from {{ source('wikijs_public_stream', 'groups') }}
    where "_meta/op" != 'd'
)

select *
from final
