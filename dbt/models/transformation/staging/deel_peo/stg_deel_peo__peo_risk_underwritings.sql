--stg_deel_peo__peo_risk_underwritings.sql

{{ config(
    materialized = 'view',
    schema = 'deel_peo',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        id as peo_risk_underwriting_id,
        public_id,
        external_entity_id,
        signature_id,
        submission_file_id,

        -- Strings
        company_details,
        payroll_provider,
        employee_equipments_details,
        crunchbase_link,
        pay_frequency,

        -- Numerics
        in_business_since,
        naics_code,

        -- Booleans
        has_other_entity_use_this_ein,
        handle_diverse_equipments,
        has_exclusion_from_work_compensation_coverage,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        operation_start_time,
        operation_end_time

        -- Semi-structured data

    from {{ source('deel_peo', 'peo_risk_underwritings') }}
    where _fivetran_deleted = false
)

select *
from final
