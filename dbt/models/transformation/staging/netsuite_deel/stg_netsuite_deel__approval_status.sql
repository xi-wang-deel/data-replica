-- stg_netsuite_deel__approval_status.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'approval_status_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as approval_status_id,
        -- Strings
        name as approval_status_name,
        -- Timestamps
        _fivetran_synced

    from {{ source('netsuite2', 'approvalstatus') }}
    where
        _fivetran_deleted = false
        and date_deleted is null
)

select *
from final