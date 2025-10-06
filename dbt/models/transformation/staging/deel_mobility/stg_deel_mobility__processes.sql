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
        null::varchar as agent_id,
        active_agent_id,
        case_id,
        process_type_id,
        null::varchar as case_process_config_id,
        null::varchar as hrx_agent_id,
        null::varchar as gm_agent_id,
        null::varchar as csm_agent_id,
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
        null::date as expected_completion_date,
        rfe_deadline as rfe_deadline_date,

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'processes') }}
    where
        "_meta/op" != 'd'
)

select *
from final
