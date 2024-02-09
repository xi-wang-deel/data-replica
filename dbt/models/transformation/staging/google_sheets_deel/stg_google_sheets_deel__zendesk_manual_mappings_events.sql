-- stg_google_sheets_deel__zendesk_manual_mappings_events.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['zendesk_support']
  )
}}

with final as (
    select
        event as event_name,
        event_category,
        event_type,
        owner,
        description,
        logic_tags,
        tags,
        logic_tags_2,
        tags_2,
        logic_tags_3,
        tags_3,
        logic_group_category,
        group_category,
        logic_requester,
        requester,
        replace(ltrim(concat(
            coalesce(coalesce(concat('tag ', logic_tags, tags), null), ''),
            coalesce(coalesce(concat(logic_tags_2, tags_2), null), ''),
            coalesce(coalesce(concat(logic_tags_3, tags_3), null), ''),
            coalesce(coalesce(concat('and group_category ', logic_group_category, group_category), null), ''),
            coalesce(coalesce(concat('and email ', logic_requester, requester), null), '')
        ), 'and '), ')and', ') and') as sql_key

    from
        {{ source('google_sheets', 'data_zendesk_manual_mappings_repository_events') }}
)

select * from final
