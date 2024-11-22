--  ic_contract_terminations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        contract_termination_id,
        termination_reason_id,
        organization_id,
        initiated_by_profile_id,
        contract_id,
        termination_letter_id,
        termination_letter_file_id,
        termination_impact_id,
        custom_termination_reason_id,

        -- Strings
        contract_type,
        contract_type_group,
        termination_reason,
        termination_type,
        frequency,
        initiated_by_side,
        description,
        cancel_signature_reason,
        signature_requirement_type,


        -- Numerics

        -- Booleans
        is_addressable,
        is_termination_letter_signed,
        is_eligible_for_rehire,


        -- Dates
        completion_date,
        completion_plain_date,
        old_completion_plain_date,

        -- Timestamps
        created_at,
        updated_at,
        termination_letter_client_signed_at,
        termination_letter_worker_signed_at,
        termination_letter_signed_at,
        termination_letter_created_at,
        extended_at


        -- Semi-structured data
    from {{ ref('int_ic_contract_terminations') }}
)

select *
from final
