-- stg_deel_public__hris_workflow_step_histories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hris_workflow_step_history_id,
        oid,
        hris_workflow_history_id,

        -- strings
        error_message,
        action_type_name,
        status,

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        execution_date::timestamp_tz as execution_date,

        -- Semi-structured data
        additional_info

    from {{ source('deel_public_stream', 'hris_workflow_step_histories') }}
    where
        "_meta/op" != 'd'
)

select *
from final
