-- stg_google_sheets_deel__jira_manual_mappings_groups

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['zendesk_support']
  )
}}

with final as (
    select
        _row as pk,
        field as field_name,
        fieldvalue as field_value,
        groupcategory as group_category,
        inserted_at

    from
        {{ source('google_sheets_inhouse_ingestion', 'jira_groups') }}
)

select * from final
