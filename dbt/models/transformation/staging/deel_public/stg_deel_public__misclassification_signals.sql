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
        id as misclassification_signal_id,
        contract_id,

        -- Strings
        data_point as signal_data_point,
        status as signal_status,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'misclassification_signals') }}
    where
        "_meta/op" != 'd'

)

select *
from final
