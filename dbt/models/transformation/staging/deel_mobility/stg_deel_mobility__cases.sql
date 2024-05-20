-- stg_deel_mobility__cases.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as case_id,
        case_type_id,
        contract_oid,
        applicant_id,
        organization_id,
        updated_by as updated_by_id,
        new_case_id,

        -- Strings
        country,
        status,
        closure_reason_type,
        closure_note,
        origin,


        -- Numerics

        -- Booleans
        is_onboarding,

        -- Dates
        expected_completion_date::date as expected_completion_date,
        -- Timestamps

        created_at,
        updated_at,
        closed_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'cases') }}
    where
        _fivetran_deleted = false
)

select *
from final
