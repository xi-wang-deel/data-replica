-- stg_google_sheets_deel__zendesk_manual_mappings_channels

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['zendesk_support']
  )
}}

with final as (
    select
        concat('''', via_channel, '''') as via_channel,
        concat('''', via_channel_category, '''') as via_channel_category,
        description,
        logic_channel,
        channel,
        logic_tags,
        tags,
        replace(ltrim(concat(
            coalesce(coalesce(concat('via_channel ', logic_channel, channel), null), ''),
            coalesce(coalesce(concat('and tag ', logic_tags, tags), null), '')
        ), 'and '), ')and', ') and') as sql_key

    from
        {{ source('google_sheets_inhouse_ingestion', 'data_zendesk_manual_mappings_repository_channels') }}
)

select * from final
