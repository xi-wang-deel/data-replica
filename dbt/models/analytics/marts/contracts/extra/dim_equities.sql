-- dim_equities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
) }}

-- taking contract with the latest activation date if 2 contracts are active at the same time per hris profile.
with latest_contract_activation as (
    select
        hris_profile_id,
        max(activated_at) as latest_activated_at
    from {{ ref('int_contracts') }}
    where is_active_now
    group by 1
),

-- grabbing the current primary contract details
primary_contract as (
    select
        c.hris_profile_id,
        c.contract_id as primary_contract_id,
        c.contract_type_main as primary_contract_type,
        c.activated_at as primary_contract_activated_at
    from {{ ref('int_contracts') }} as c
        inner join latest_contract_activation as la
            on
                c.hris_profile_id = la.hris_profile_id
                and c.activated_at = la.latest_activated_at
),

-- getting the earliest contract activation date of an hris profile
min_contract_activation as (
    select
        hris_profile_id,
        min(activated_at) as min_activated_at
    from {{ ref('int_contracts') }}
    group by 1
),

final as (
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
        pc.primary_contract_id,
        pc.primary_contract_type,

        -- Numerics
        e.value,
        e.quantity,
        e.exercise_price,
        e.vesting_length,
        e.tranches,
        e.cliff_period,

        -- Booleans
        iff(mca.min_activated_at::date > e.created_at::date, true, false) as is_equity_grant_given_before_contract_activation,
        iff(pc.primary_contract_id is null, true, false) as has_hris_profile_no_active_contract,

        -- Dates
        e.grant_date,
        e.option_expiration,
        e.vesting_start_date,

        -- Timestamps
        e.created_at,
        e.updated_at,
        e.deleted_at,
        pc.primary_contract_activated_at

    from {{ ref('stg_deel_public__equities') }} as e
        left join primary_contract as pc
            on e.hris_profile_id = pc.hris_profile_id
        left join min_contract_activation as mca
            on e.hris_profile_id = mca.hris_profile_id

)

select *
from final
