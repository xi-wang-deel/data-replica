-- int_equities.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['daily'],
    enabled = false
) }}


with final as (
    select
        -- IDs
        e.equity_id,
        e.public_id,
        e.hris_profile_id,
        e.organization_id,
        e.equity_type_id,
        e.equity_grant_type_id,

        -- Strings
        e.grant_name,
        e.grant_status,
        e.additional_grant_requirements_and_restrictions,
        e.other_information,
        e.value_currency,
        e.exercise_price_currency,
        e.source,
        -- these are only valid for new records, equity_id > 4466
        et.name as equity_type_name,
        et.order_number as equity_type_order_number,
        egt.name as equity_grant_type_name,
        egt.order_number as equity_grant_type_number,

        -- Numerics
        e.value,
        e.quantity,
        e.exercise_price,
        e.vesting_length,
        e.tranches,
        e.cliff_period,

        -- Booleans
        iff(eep.hris_profile_id is not null and eep.disabled_at >= current_date, true, false) as is_under_risk,

        -- Dates
        e.grant_date,
        e.option_expiration,
        e.vesting_start_date,

        -- Timestamps
        e.created_at,
        e.updated_at,
        e.deleted_at

    from {{ ref('stg_deel_public__equities') }} as e
        left join {{ ref('stg_deel_public__equity_types') }} as et --these are only valid for new records, equity_id > 4466
            on e.equity_type_id = et.equity_type_id
        left join {{ ref('stg_deel_public__equity_grant_types') }} as egt --these are only valid for new records, equity_id > 4466
            on e.equity_grant_type_id = egt.equity_grant_type_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as eep
            on e.hris_profile_id = eep.hris_profile_id

)

select *
from final
