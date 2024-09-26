-- stg_google_sheets_deel__paygroup_managed_payroll_input.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        _row as unique_key,

        -- Strings
        company_entity_name as legal_entity_name,
        entity_country as legal_entity_country,
        company_group_name,
        pyg_subsidiary,

        -- Numbers
        payslips as count_payslips,
        employees as count_employees,

        -- Booleans

        -- Dates
        month,

        -- Timestamps
        _fivetran_synced as fivetran_synced_at

    from {{ source('google_sheets', 'paygroup_managed_payroll_input') }}
)

select *
from final
