--zendesk_manual_mappings__groups_snapshot.sql

{% snapshot zendesk_manual_mappings__groups_snapshot %}

{{ config(
    tags = ['zendesk_snapshot', 'zendesk_support'],
    target_schema = 'zendesk_support',
    unique_key = 'group_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes=True,
  )
}}


    select
        group_id::number as group_id,
        ops_department,
        group_category,
        group_subcategory,
        operational_unit,
        level,
        poc,
        description
    from
        {{ source('google_sheets_inhouse_ingestion', 'data_zendesk_manual_mappings_repository_groups') }}

{% endsnapshot %}
