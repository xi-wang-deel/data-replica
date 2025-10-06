-- stg_deel_payroll_data_sync_hub__provider_change_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    tags = ['daily']
  )
}}

with final as (
    select
        -- ids
        id::string as payroll_data_sync_hub_id,
        data['runId']::string as payroll_run_id,
        data['entityId']::string as entity_id,
        data['companyId']::string as provider_legal_entity_id,
        data['employeeId']::string as provider_employee_id,

        -- strings
        provider,
        data['entity']::string as entity_name,
        data['source']::string as source,
        data['updateType']::string as update_type,
        data['companyName']::string as provider_legal_entity_name,
        data['employeeNumber']::string as provider_employee_number,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at::timestamp_ntz as created_at,
        timestamp::timestamp_ntz as provider_timestamp
        -- semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'provider_change_logs') }}
    where
        "_meta/op" != 'd'
        and data['updateType']::string != 'Delete'
)

select *
from final
