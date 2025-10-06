-- stg_ddd_l2__ben_l2_contract_benefit_live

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
        id as contract_benefit_id,

        -- IDs
        _transaction_id as transaction_id,
        employee_provider_name,
        contract_id,
        group_id,
        organization_id,
        worker_id,
        _id,

        -- Strings
        _source_schema as source_schema,
        benefit_name,
        number_of_dependents,
        employee_plan_name,
        _version as version,
        enrollment_status,
        period,
        rejection_reason,
        _source_table as source_table,

        -- Numerics

        -- Booleans
        has_disability,

        -- Dates

        -- Timestamps
        asserted_to,
        last_ingest_date,
        asserted_from,
        _processing_timestamp as processing_timestamp,
        effective_from,
        _source_ts_ms as source_system_timestamp,
        effective_to,

        -- Semi-structured data

        -- Other
        current_period_employee_coverage_cost,
        current_period_dependents_coverage_cost,
        annual_total_cost,
        current_period_total_cost,
        current_period_employer_contribution,
        current_period_employee_contribution,
        annual_employer_contribution,
        annual_employee_contribution

    from {{ source('ddd_l2', 'ben_l2_contract_benefit_live') }}
)

select *
from final
