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
        _fivetran_synced,
        execution_date,

        -- Semi-structured data
        additional_info

    from {{ source('deel_public', 'hris_workflow_step_histories') }}
    where
        _fivetran_deleted = false
)

select *
from final
