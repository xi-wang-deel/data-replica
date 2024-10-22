-- equities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
    enabled = false
) }}

with final as (
    select
        -- IDs
        equity_id,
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

        -- these are only valid for new records, equity_id > 4466
        equity_type_name,
        equity_type_order_number,
        equity_grant_type_name,
        equity_grant_type_number,


        -- Numerics
        value,
        quantity,
        exercise_price,
        vesting_length,
        tranches,
        cliff_period,

        -- Booleans
        is_under_risk,

        -- Dates
        grant_date,
        option_expiration,
        vesting_start_date,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

    from {{ ref('int_equities') }}
)

select *
from final
