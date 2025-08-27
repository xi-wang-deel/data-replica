-- stg_deel_public__hris_workflow_histories.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as hris_workflow_execution_id,
        oid,
        execution_id,
        hris_workflow_id,
        organization_id,

        -- Strings
        name,
        status,

        -- Timestamps
        execution_date,
        _fivetran_deleted,
        _fivetran_synced

    from {{ source('deel_public', 'hris_workflow_histories') }}
)

select *
from final
