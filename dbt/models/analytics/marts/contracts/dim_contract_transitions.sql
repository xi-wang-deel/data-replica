--  dim_contract_transitions

{{
  config(
    materialized = 'table',
    unique_key = 'contract_transition_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly'],
  )
}}

with final as (
    select

        contract_transition_id,
        old_contract_oid,
        old_organization_id,
        old_hris_profile_id,
        new_contract_oid,
        new_organization_id,
        new_hris_profile_id,

        -- Strings
        old_contract_type,
        old_contract_type_main,
        new_contract_type,
        new_contract_type_main,
        transition_status,

        -- Booelans,
        is_old_contract_shielded,
        is_new_contract_shielded,

        -- Timestamps
        created_at,
        updated_at,
        old_activated_at,
        old_deactivated_at,
        new_activated_at,
        new_deactivated_at

    from {{ ref('int_contract_transitions') }}

)

select *
from final
