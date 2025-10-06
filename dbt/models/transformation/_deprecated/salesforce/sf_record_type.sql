{{ config(
    materialized = 'table',
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = false
  )
}}
with base as (
    select
        id as record_type_id,
        name,
        developer_name,
        namespace_prefix,
        description,
        business_process_id,
        sobject_type,
        is_active,
        created_by_id,
        last_modified_by_id,
        last_modified_date,
        system_modstamp

    from {{ source('salesforce', 'record_type') }}
)

    select * from base
