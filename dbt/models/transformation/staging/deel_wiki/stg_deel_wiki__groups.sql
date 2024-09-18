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
        _fivetran_synced,


        -- Semi-structured data
        permissions as group_permissions,
        pagerules as group_page_rules

    from {{ source('wiki_public', 'groups') }}
    where _fivetran_deleted = false
)

select *
from final
