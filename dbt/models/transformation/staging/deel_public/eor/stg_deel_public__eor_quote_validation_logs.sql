-- stg_deel_public__eor_quote_validation_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        public_id as eor_quote_validation_log_id,
        client_profile_id,
        client_organization_id,
        eor_contract_id,

        -- Strings
        job_scope,
        job_title,
        names:clientLegalEntityName::string as client_legal_entity_name,
        names:clientOrganizationName::string as client_organization_name,
        names:employeeName::string as employee_name,
        names:eorName::string as eor_name,
        source,

        -- Booleans
        is_validation_passed,
        "_meta/op" = 'd' as is_expired,

        -- Timestamps
        expires_at::timestamp_tz as expires_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured Data
        parse_json(logs) as logs

    from {{ source('deel_public_stream', 'eor_quote_validation_logs') }}

)

select *
from final
