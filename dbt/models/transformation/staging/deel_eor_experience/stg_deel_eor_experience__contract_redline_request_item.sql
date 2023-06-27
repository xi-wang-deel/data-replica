-- stg_deel_eor_experience__contract_redline_request_item.sql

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
      id as redline_request_item_id,
      contract_redline_request_id,
      item_settings_id,

      -- Strings
      status,
      reason_to_change as redline_request_reason_type,
      custom_change as custom_redline_request_reason_type,
      -- Numerics
      -- Booleans
      -- Dates
      -- Timestamps
      created_at,
      updated_at
      -- Semi-structured data

    from {{ source('deel_eor_experience', 'contract_redline_request_item') }}
    where _fivetran_deleted = false

)

select * 
from final
