-- stg_google_sheets_deel__jira_manual_mappings_customfields

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        customfield_id,
        created_by,
        customfield_status,
        field_type,
        projects_using_field,
        available_in_snowflake_y_n as is_available_in_snowflake,
        snowflake_name as field_snowflake_name,
        snowflake_field_selection,
        customfield_categories,
        coalesce(customfield_subcategories, 'other') as customfield_subcategories

    from
        {{ source('google_sheets_inhouse_ingestion', 'data_jira_manual_mappings_repository_customfields') }}
    order by customfield_id asc
)

select * from final
where is_available_in_snowflake = 'Y'
