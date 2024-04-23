-- stg_deel_public__hris_employments.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_employment_id,
        hris_profile_id,
        contract_oid,
        team_id,
        client_legal_entity_id,

        -- Strings
        job_title,
        seniority_level,
        hiring_status,
        amendment_status,
        contract_coverage,
        name,
        state,
        country,

        -- Numerics

        -- Booleans
        is_primary,

        -- Dates
        start_date,

        -- Timestamps
        completion_date,
        created_at,
        updated_at


        -- Semi-structured data

    from {{ source('deel_public', 'hris_employments') }}
    where _fivetran_deleted = false
)

select *
from final