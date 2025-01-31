-- stg_deel_time_off__employments.sql

{{ config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as time_off_employment_id,
        uid,
        profile_id,
        contract_id,
        eor_legal_entity_id,
        client_legal_entity_id,

        -- Strings
        status,
        country,
        state,
        worker_type,

        -- Numerics
        part_time_percentage,

        -- Booleans
        _fivetran_deleted,
        is_ended,

        -- Dates
        start_date,
        accrual_start_date,
        request_start_date,
        end_date,
        organization_start_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
    from {{ source('deel_time_off', 'employments') }}
    where _fivetran_deleted = false
)

select *
from final
