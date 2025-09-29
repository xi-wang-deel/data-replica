-- dim_equities.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

-- taking contract with the latest activation date if 2 contracts are active at the same time per hris profile.
with latest_contract_activation as (
    select
        hris_profile_id,
        max(activated_at) as latest_activated_at
    from {{ ref('int_contracts') }}
    where
        is_active_now
        and contract_id not in ('1966540', '2003414')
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
        e.equity_grant_id,
        e.equity_grant_profile_id,
        e.reference_id,
        egp.hris_profile_id,
        e.organization_id,
        e.equity_type_id,
        e.equity_grant_type_id,

        -- Strings
        e.grant_name,
        e.grant_status,
        e.additional_grant_requirements_and_restrictions,
        e.other_information,
        e.grant_currency as value_currency,
        e.exercise_price_currency,
        e.source,
        pc.primary_contract_id,
        pc.primary_contract_type,
        e.tax_jurisdiction_country_when_granted,
        e.current_tax_jurisdiction_country,
        e.eor_relationship,
        e.verification_status,
        e.equity_grant_type,
        e.created_by,

        -- Numerics
        e.value,
        e.quantity,
        e.exercise_price,
        e.vesting_length,
        e.fmv_when_granted,
        e.tranches,
        e.cliff_period,

        -- Booleans
        iff(mca.min_activated_at::date > e.grant_date::date, true, false) as is_equity_grant_given_before_contract_activation,
        iff(pc.primary_contract_id is null, true, false) as has_hris_profile_no_active_contract,

        -- Dates
        e.grant_date,
        e.option_expiration_date,
        e.vesting_start_date,

        -- Timestamps
        e.archived_at,
        e.created_at,
        e.updated_at,
        pc.primary_contract_activated_at

    from {{ ref('stg_deel_public__equity_grants') }} as e
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on e.equity_grant_profile_id = egp.equity_grant_profile_id
        left join primary_contract as pc
            on egp.hris_profile_id = pc.hris_profile_id
        left join min_contract_activation as mca
            on egp.hris_profile_id = mca.hris_profile_id


)

select *
from final
