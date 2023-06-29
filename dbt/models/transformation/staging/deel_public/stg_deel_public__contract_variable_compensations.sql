-- stg_deel_public__contract_variable_compensations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'contract_variable_compensation_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as contract_variable_compensation_id,
        original_variable_compensation_id,

        -- Strings
        title,
        currency,
        conditions,
        type,
        frequency,
        attachment_key,
        attachment_file_name,
        status,

        -- Numerics
        compensation_amount,

        -- Booleans
        _fivetran_deleted,

        -- Dates
        effective_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data


    from {{ source('deel_public', 'contract_variable_compensations') }}
)

select *
from final
