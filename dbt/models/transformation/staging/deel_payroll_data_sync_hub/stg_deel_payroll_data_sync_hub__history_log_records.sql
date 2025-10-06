-- stg_deel_payroll_data_sync_hub__history_log_records.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'history_log_record_id',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        id::string as history_log_record_id,
        contract_oid,
        triggered_by::string as triggered_by_profile_id,
        legal_entity_id::string as legal_entity_id,
        parse_json(event::varchar):data:cycleId::string as payroll_tracking_cycles_id,

        -- Strings
        source::string as source,
        target::string as target,
        country,
        entity_name::string as entity_name,
        message,
        status::string as status,
        sync_mode::string as sync_mode,
        event_kind::string as event_kind,

        -- Numerics
        -- Booleans
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'history_log_records') }}
    where "_meta/op" != 'd'
)

select *
from final
