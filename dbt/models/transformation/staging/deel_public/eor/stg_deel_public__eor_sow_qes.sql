-- stg_deel_public__eor_sow_qes.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'qes_db_id',
    tags = ['hourly']
) }}

with final as (
    select
    -- IDs
    id as qes_db_id,
    qes_id,
    eor_sow_id,
    qes_verification_program_id,

    -- Strings
    qes_status,

    -- Numerics

    -- Booleans
    qes_verification_program_id = 3 as is_off_platform,
    qes_verification_program_id = 2 as is_on_platform,

    -- Dates

    -- Timestamps
    created_at,
    updated_at,
    _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public', 'eor_sow_qes') }}
    where _fivetran_deleted = false
)

select *
from final
