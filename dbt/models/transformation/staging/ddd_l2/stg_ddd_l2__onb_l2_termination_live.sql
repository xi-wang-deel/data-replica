-- stg_ddd_l2__onb_l2_termination_live

{{
  config(
    materialized = 'view',
    schema = 'ddd_l2',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as termination_id,

        -- IDs
        ended_by_profile_id,
        contract_id,
        worker_id,
        group_id,
        organization_id,
        _transaction_id as transaction_id,
        _id,

        -- Strings
        eligible_for_rehire,
        termination_details,
        _source_table as source_table,
        termination_impact,
        probation_period,
        termination_type,
        termination_reason,
        status,
        quantity_reminders_sent,
        _source_schema as source_schema,
        refund_currency,
        refund_total,
        custom_termination_reason,
        desired_end_date,
        time_off_used,
        _version as version,
        termination_letter_signature_type,
        termination_letter_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        termination_letter_worker_signed_at,
        legal_end_date,
        end_date,
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,
        termination_letter_client_signed_at,
        termination_request_date

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'onb_l2_termination_live') }}
)

select *
from final
