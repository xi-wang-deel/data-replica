-- int_eor_redline_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (

    select 
     -- IDs
        r.redline_request_id,
        r.eor_contract_id,
        r.creator_profile_id,
        r.jira_issue_id,
        ri.redline_request_item_id,
        ris.redline_request_item_settings_id,

        -- Strings
        r.status as redline_request_status,
        ri.status as redline_request_item_status,
        r.current_step,
        ris.redline_request_type,
        ri.redline_request_reason_type,
        ri.custom_redline_request_reason_type,

        -- Numerics
        -- Booleans
        r.is_confirmed_completed,
        r.is_applied_to_all_eor_employees,
        ris.is_advanced,
        ris.is_enabled,
        -- Dates
        -- Timestamps
        r.created_at,
        r.resolution_at,
        r.cancellation_at,
        r.updated_at
        -- Semi-structured data

    from {{ ref('stg_deel_eor_experience__contract_redline_request') }} r
    left join {{ ref('stg_deel_eor_experience__contract_redline_request_item') }} ri
        on r.redline_request_id = ri.contract_redline_request_id
    left join {{ ref('stg_deel_eor_experience__contract_redline_request_item_settings') }} ris
        on ris.redline_request_item_settings_id = ri.item_settings_id
)

select *
from final
