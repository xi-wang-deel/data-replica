-- stg_deel_public__g2n_report_validations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as g2n_report_validation_id,
        g2n_report_id::string as g2n_report_id,
        oid::string as contract_oid,
        contract_id::string as contract_id,

        -- Strings
        category::string as category,
        employee::string as employee_name,
        data_type::string as data_type,
        column_name::string as column_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'g2n_report_validations') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
