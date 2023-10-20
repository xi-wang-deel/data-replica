-- stg_deel_public__payroll_support_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- Ids
        id as payroll_support_request_id,
        public_id,
        zendesk_ticket_id,
        legal_entity_id,
        payroll_event_id,
        affected_employee_contract_id,
        created_by_profile_id,

        -- Strings
        payroll_event_version,
        status,
        subject,
        payroll_step,

        -- Numerics

        -- Booleans
        affects_all_employees as does_affect_all_employees,
        created_by_deel as was_created_by_deel,

        -- Timestamps
        created_at,
        updated_at,
        closed_at,
        last_synced as last_synced_at

        -- Semi structured data

    from {{ source('deel_public', 'payroll_support_requests') }}
    where _fivetran_deleted = false
)

select *
from final
