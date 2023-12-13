-- stg_deel_public__misclassification_signals.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as signal_id,
        contract_id,

        -- Strings
        data_point as signal_data_point,
        status as signal_status,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at as signal_created_at,
        updated_at as signal_updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'misclassification_signals') }}
    where
        _fivetran_deleted = false

)

select *
from final
