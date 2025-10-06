-- stg_deel_public__g2n_report_validations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as g2n_report_validation_id,
        g2n_report_id,
        oid as contract_oid,
        contract_id,

        -- Strings
        category,
        employee as employee_name,
        data_type,
        column_name,

        -- Numerics

        -- Booleans
        data['payrollReportValue']::string = 'Exists' as is_contract_in_client_payroll_report,

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'g2n_report_validations') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
