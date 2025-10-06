-- stg_ddd_l2__ic_l2_work_statement_live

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
        id as work_statement_id,

        -- IDs
        organization_id,
        _transaction_id as transaction_id,
        amended_work_statement_id,
        _id,
        contract_id,
        contractor_profile_id,
        group_id,
        client_profile_id,
        worker_id,

        -- Strings
        payment_cycle_due_type,
        status,
        special_clause,
        _source_schema as source_schema,
        seniority_level,
        _source_table as source_table,
        payment_cycle_due_days,
        payment_cycle_end_type,
        client_signature,
        _version as version,
        job_title_name,
        contractor_signature,
        rate,
        work_scale,
        currency,
        payment_cycle_scale,
        scope,
        seniority_name,
        payment_cycle_end_day,

        -- Numerics

        -- Booleans
        pay_before_weekends,

        -- Dates
        completion_date,
        effective_date,
        first_pay_date,
        start_date,
        closest_affected_pay_date,

        -- Timestamps
        client_signed_at,
        completion_timestamp,
        effective_timestamp,
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp,
        deleted_at,
        contractor_signed_at,
        signed_at

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'ic_l2_work_statement_live') }}
)

select *
from final
