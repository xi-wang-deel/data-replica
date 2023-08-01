-- stg_deel_eor_experience__contract_redline_request.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (

  select
      -- IDs
      id as redline_request_id,
      eor_contract_id,
      creator_profile_id,
      jira_issue_id,

      -- Strings
      status,
      current_step,

      -- Numerics
      -- Booleans
      confirmed_completed as is_confirmed_completed,
      apply_to_all as is_applied_to_all_eor_employees,
      -- Dates
      -- Timestamps
      created_at,
      resolution_date as resolution_at,
      cancellation_date as cancellation_at,
      updated_at
      -- Semi-structured data

  from {{ source('deel_eor_experience', 'contract_redline_request') }}
  where _fivetran_deleted = false

)

select * 
from final
