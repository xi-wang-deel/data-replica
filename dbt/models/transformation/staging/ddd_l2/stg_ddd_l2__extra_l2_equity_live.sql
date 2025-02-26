-- stg_ddd_l2__extra_l2_equity_live

{{
  config(
    materialized = 'view',
    schema = 'ddd_l2',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as equity_id,

        -- IDs
        worker_id,
        _transaction_id as transaction_id,
        _id,
        organization_id,

        -- Strings
        tranches,
        _source_schema as source_schema,
        _source_table as source_table,
        value_currency,
        vesting_length,
        quantity,
        equity_grant_type,
        other_information,
        grant_name,
        source,
        additional_requirements,
        equity_type,
        vested_quantity,
        grant_status,
        _version as version,
        exercise_price_currency,
        exercise_price,
        value,
        cliff_period,

        -- Numerics

        -- Booleans

        -- Dates
        option_expiration_date,
        vesting_start_date,
        grant_date,

        -- Timestamps
        _processing_timestamp as processing_timestamp,
        _source_ts_ms as source_system_timestamp

        -- Semi-structured data

        -- Other

    from {{ source('ddd_l2', 'extra_l2_equity_live') }}
)

select *
from final
