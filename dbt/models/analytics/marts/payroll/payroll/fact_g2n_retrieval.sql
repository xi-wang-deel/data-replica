-- fact_g2n_retrieval.sql

{{ config(
    materialized = 'table',
    unique_key = 'history_log_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with g2n_retrieval as (
    select *
    from {{ ref('stg_deel_payroll_data_sync_hub__history_log_records') }}
    where event_kind = 'G2N_RETRIEVAL'
),

entity_type as (
    select distinct -- one entity could have two more record but cannot be 2+ experience type
        payroll_legal_entity_id,
        experience_type
    from {{ ref('stg_deel_employment__payroll_settings') }}
    where is_payroll_entity_setting_active -- active settings
),

final as (
    select
        -- IDs
        gr.history_log_record_id,
        gr.triggered_by_profile_id,
        gr.legal_entity_id,
        gr.payroll_tracking_cycles_id,
        ptc.cycle_id as payroll_event_id,

        -- Strings
        gr.source,
        gr.target,
        gr.country,
        gr.entity_name,
        gr.status,
        gr.sync_mode,
        et.experience_type,

        -- Numerics

        -- Booleans
        true as is_payroll_integration, --All the records in this table are created through the integration

        -- Dates

        -- Timestamps
        gr.created_at,
        gr.updated_at

    from g2n_retrieval as gr
        inner join entity_type as et
            on gr.legal_entity_id = et.payroll_legal_entity_id
        left join {{ ref('stg_deel_payroll_control_center__payroll_tracking_cycles') }} as ptc
            on gr.payroll_tracking_cycles_id = ptc.pcc_payroll_tracking_cycles_id
)

select *
from final
