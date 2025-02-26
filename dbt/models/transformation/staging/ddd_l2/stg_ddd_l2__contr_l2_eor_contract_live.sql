-- stg_ddd_l2__contr_l2_eor_contract_live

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
        id as eor_contract_id,

        -- IDs
        _id,
        organization_id,
        _transaction_id as transaction_id,

        -- Strings
        _version as version,
        employment_term,
        work_arrangement,
        contract_type,
        scope,
        annual_salary,
        _source_schema as source_schema,
        _source_table as source_table,
        job_title,
        currency,
        probation_period,
        signing_bonus,
        worker_state,
        status,
        employment_type,
        seniority_level,
        work_hours_per_week,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        contractual_end_date,
        start_date,
        _source_ts_ms as source_system_timestamp,
        end_date,
        seniority_date,
        _processing_timestamp as processing_timestamp,

        -- Semi-structured data
        fixed_allowances,
        incentive_plans,

        -- Other
        notice_period,
        variable_compensation

    from {{ source('ddd_l2', 'contr_l2_eor_contract_live') }}
)

select *
from final
