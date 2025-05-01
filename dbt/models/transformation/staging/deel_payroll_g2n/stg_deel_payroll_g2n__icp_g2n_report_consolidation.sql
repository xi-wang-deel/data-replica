-- stg_deel_payroll_g2n__icp_g2n_report_consolidation.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'icp_g2n_report_consolidation_id',
    tags = ['hourly']
) }}



with final as (
    select

        -- IDs
        id as icp_g2n_report_consolidation_id,
        cycle_id as payroll_event_id,
        payroll_package_id,

        -- Strings
        matching_column,

        -- Numerics
        payroll_package_version,

        -- Booleans
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'icp_g2n_report_consolidation') }}
    where _fivetran_deleted = false
)

select *
from final
