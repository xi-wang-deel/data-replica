-- eor_contract_change_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_change_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (

    select
        -- IDs
        contract_change_request_id,
        amendment_flow_id,
        eor_contract_id,
        redline_request_id,
        confirmed_by_client_profile_id,
        created_by_client_profile_id,

        -- Strings
        client_confirm_signature,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        change_reasons

    from {{ ref('stg_deel_eor_experience__contract_change_requests') }}

)

select *
from final
