-- stg_deel_public__g2n_report.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as g2n_report_id,
        payroll_event_id,
        client_legal_entity_id,
        payroll_event_external_id,
        icp_country_id,
        updater_id,


        -- Strings

        -- Numerics
        total_cost,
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
        created_at,
        deleted_at,
        updated_at,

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
        and payroll_legal_entity_id not in ('70764', '86756', '85357', '84304', '84073', '79350', '73600', '68730', '62505', '95920', '96121', '44091', '55062')
        and {{ filter_out_test_entity_id('payroll_legal_entity_id') }}
)

select *
from final
