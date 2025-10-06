-- stg_deel_public_stream__equities

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as equity_id,

        -- IDs
        organization_id,
        public_id,
        equity_type_id,
        equity_grant_type_id,
        hris_profile_id,

        -- Strings
        value_currency,
        source,
        external_source_url,
        grant_name,
        exercise_price_currency,
        grant_status,
        "_meta/op" as meta_op,
        additional_grant_requirements_and_restrictions,
        other_information,

        -- Numerics
        tranches,
        vesting_length,
        vested_quantity,
        cliff_period,
        quantity,
        exercise_price,
        value,

        -- Booleans

        -- Dates
        grant_date,
        option_expiration,
        vesting_start_date,

        -- Timestamps

        -- Semi-structured data


        -- Other
        flow_published_at,
        updated_at,
        created_at,
        deleted_at

    from {{ source('deel_public_stream', 'equities_live') }}
    where "_meta/op" != 'd'
)

select *
from final
