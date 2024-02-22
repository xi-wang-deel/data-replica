-- stg_deel_public__g2n_report.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as g2n_report_id,
        payroll_event_id,
        client_legal_entity_id,
        payroll_event_external_id,
        icp_country_id,
        updater_id,


        -- Strings

        -- Numerics
        total_cost as employer_cost,
        number_of_validations,
        net_salaries,
        liabilities,
        total_paid_through_deel,
        number_of_errors,

        -- Booleans
        has_blocking_errors,

        -- Dates

        -- Timestamps
        work_cycle_start,
        work_cycle_end,
        pay_date,
        created_at as g2n_created_at,
        deleted_at as g2n_deleted_at,
        updated_at as g2n_updated_at,

        -- Semi-structured data
        report_data_old,
        validations_old,
        errors_old,
        report_data,
        validations,
        errors

    from {{ source('deel_public', 'g2n_report') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_entity_id('client_legal_entity_id') }}
)

select *
from final
