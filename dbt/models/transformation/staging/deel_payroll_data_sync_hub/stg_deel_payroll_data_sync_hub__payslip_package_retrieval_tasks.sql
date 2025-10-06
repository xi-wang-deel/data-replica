-- stg_deel_payroll_data_sync_hub__payslip_package_retrieval_tasks.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_data_sync_hub',
    unique_key = 'payslip_package_retrieval_task_id',
    tags = ['daily']
) }}

with final as (
    select

        -- IDs
        id::string as payslip_package_retrieval_task_id,
        legal_entity_id::string as legal_entity_id,
        organization_id::string as organization_id,
        payroll_event_id,
        payroll_package_id::string as payroll_package_id,
        profile_id::string as profile_id,

        -- Strings
        status,
        vendor,

        -- Numerics
        expected_payslip_count as count_expected_payslips,
        processed_payslip_count as count_processed_payslips,

        -- Booleans
        -- Dates
        work_cycle_start::date as cycle_start_date,
        work_cycle_end::date as cycle_end_date,

        -- Timestamps
        created_at::timestamp_tz as retrieval_created_at,
        updated_at::timestamp_tz as retrieval_updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_data_sync_hub_stream', 'payslip_package_retrieval_tasks') }}
    where "_meta/op" != 'd'
)

select *
from final
