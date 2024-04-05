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
        regexp_replace(sql_logic, '_''', '''') as sql_logic,
        case
            when event_name = 'compiled' then regexp_replace(sql_logic, '_''', '''')
            when
                sql_logic like '%like%'
                then concat('or tag like ', regexp_substr(regexp_replace(sql_logic, '_''', ''''), 'tag like (.*)', 1, 1, 'i', 1))
        end as sql_key --creating sql_key clause that will be used in a macro to iterate over each row and see if the conditions are met

    from
        {{ source('google_sheets', 'data_zendesk_manual_mappings_repository_events') }}
)

select * from final
