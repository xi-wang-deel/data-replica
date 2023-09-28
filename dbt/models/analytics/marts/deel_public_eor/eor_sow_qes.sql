-- eor_sow_qes.sql

{{ config(
    materialized = 'table',
    unique_key = 'qes_db_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        -- IDs
        qes_db_id,
        qes_id,
        eor_sow_id,
        qes_verification_program_id,

        -- Strings
        qes_status,
        -- Numerics

        -- Booleans
        is_off_platform,
        is_on_platform,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ ref('stg_deel_public__eor_sow_qes') }}
)

select *
from final
