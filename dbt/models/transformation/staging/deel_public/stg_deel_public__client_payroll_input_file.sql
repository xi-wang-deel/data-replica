-- stg_deel_public__client_payroll_input_file.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select
        -- IDs
        id as client_payroll_input_file_id,
        public_id,
        uploader_id,
        legal_entity_id,
        payroll_event_external_id,
        payroll_automation_external_id,

        -- strings
        file_name,
        description as file_description,
        status as file_status,
        file_key,
        type as file_type,
        automation_result,

        -- numerics
        -- booleans
        -- dates
        -- timestamps
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data

    from {{ source('deel_public', 'client_payroll_input_file') }}
    where
        _fivetran_deleted = false
        and legal_entity_id != '68285' -- removing test from database
        and file_name not ilike '%test%'
)

select *
from final
