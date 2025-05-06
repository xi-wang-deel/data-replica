-- stg_deel_mobility__processes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as process_id,
        agent_id,
        active_agent_id,
        case_id,
        process_type_id,
        case_process_config_id,
        hrx_agent_id,
        gm_agent_id,
        csm_agent_id,
        last_process_status_update_id,
        document_type_id,
        legal_entity_id,

        -- Strings
        rejection_reason,
        rejection_additional_details,
        description,
        purpose,


        -- Numerics

        -- Booleans

        -- Dates
        expected_completion_date::date as expected_completion_date,
        rfe_deadline as rfe_deadline_date,

        -- Timestamps

        created_at,
        updated_at,
        deleted_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'processes') }}
    where
        _fivetran_deleted = false
)

select *
from final
