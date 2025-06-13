-- stg_deel_public__equities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as equity_id,
        public_id,
        hris_profile_id,
        organization_id,
        equity_type_id,
        equity_grant_type_id,

        -- Strings
        grant_name,
        grant_status,
        additional_grant_requirements_and_restrictions,
        other_information,
        value_currency,
        exercise_price_currency,
        source,

        -- Numerics
        value,
        quantity,
        exercise_price,
        vesting_length,
        tranches,
        cliff_period,

        -- Dates
        grant_date,
        option_expiration,
        vesting_start_date,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ source('deel_public', 'equities') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
