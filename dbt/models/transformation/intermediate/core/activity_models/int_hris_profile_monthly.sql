-- int_hris_profile_monthly.sql

{{
  config(
    schema = 'core',
    tags = ['daily', 'core', 'weekly_full_refresh'],
    materialized = 'incremental',
    unique_key = 'unique_key',
    incremental_strategy='delete+insert',
    on_schema_change = 'sync_all_columns',
    transient = false
  )
}}

-- import date values for date spine
with date_base as (
    select distinct date_trunc('month', date) as month
    from {{ ref('dim_date') }}
    where
        date <= current_date()
        {% if is_incremental() %} --noqa
        and date >= (select max(month) - interval '1 month' from {{ this }})  --noqa
        {% endif %} --noqa
),

-- getting all hris profiles and their activation dates
hris_profiles_activation_dates as (
    select
        h.*,
        -- getting the latest deactivation date of the contract if all is deactivated
        case
            when max(c.is_active_now = 1) then null
            else max(c.deactivated_at)
        end as latest_contract_deactivated_at,
        -- creating activation dates for hris profiles
        -- If hris_profile start_date is less than the created_at, then start_date, else hris_profile created_at
        iff(h.start_date < h.created_at, h.start_date, h.created_at) as activated_at,
        -- if latest contract deactivation is more than 6 months ago, deactivate the profile
        case
            when max(c.is_active_now = 1) then null
            when max(c.deactivated_at) + interval '6 months' < current_date then max(c.deactivated_at) + interval '6 months'
        end as deactivated_at
    from {{ ref('stg_deel_public__hris_profiles') }} as h
        left join {{ ref('int_contracts') }} as c
            on h.hris_profile_id = c.hris_profile_id
    group by all
),

-- Getting active hris profiles where the hris profile has at least one contract is active
active_hris_profiles as (
    select
        date_trunc('month', i.date) as month,
        i.hris_profile_id,
        count(distinct i.contract_id) as total_active_contracts,
        count(distinct case when i.contract_type_main = 'ic' and i.is_shielded then i.contract_id end) as total_active_shield_contracts,
        count(distinct case when i.contract_type_main = 'eor' then i.contract_id end) as total_active_eor_contracts
    from hris_profiles_activation_dates as hp
        inner join {{ ref('int_all_contracts_activity') }} as i
            on hp.hris_profile_id = i.hris_profile_id
    where i.is_active_on_date = true
    group by 1, 2
),

-- Getting hris profiles that are equity eligible
equity_eligible_hris_profiles as (
    select
        c.month,
        hp.hris_profile_id,
        case
            -- Clauses rely on execution order in terms of priority
            -- profiles with only shield contracts are never equity eligible
            when c.total_active_shield_contracts > 0 and c.total_active_contracts = 0 then false
            -- profiles without any eor contracts are eligible
            when c.total_active_contracts > 0 and c.total_active_eor_contracts = 0 then true
            -- profiles with eor contracts that are not enabled is not equity eligible
            when
                c.total_active_eor_contracts > 0
                and c.month between date_trunc('month', e.enabled_at)
                and coalesce(date_trunc('month', e.disabled_at), current_date) then true
            else false
        end as is_hris_profile_equity_eligible_on_date,
        iff(
            c.month between date_trunc('month', e.enabled_at)
            and coalesce(date_trunc('month', e.disabled_at), current_date), true, false
        ) as is_hris_profile_eor_equity_enabled_on_date,
        e.enabled_as_type as eor_equity_enabled_as_type,
        iff(c.total_active_contracts = 1, true, false) as has_active_contract_on_date,
        iff(c.total_active_eor_contracts = 1, true, false) as has_active_eor_contract_on_date,
        iff(c.total_active_eor_contracts > 1, true, false) as has_multiple_active_eor_contracts_on_date,
        iff(c.total_active_eor_contracts > 0 and c.total_active_eor_contracts = 0, true, false) as has_active_non_eor_contracts_on_date
    from hris_profiles_activation_dates as hp
        left join active_hris_profiles as c
            on hp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as e
            on hp.hris_profile_id = e.hris_profile_id
),

-- Number of equity grants per hris profile
equity_grants as (
    select
        hris_profile_id,
        count(distinct equity_id) as total_number_of_equity_grants,
        sum(case when source = 'MANUAL' then 1 else 0 end) as number_of_equity_grants_added_on_platform,
        sum(case when source != 'MANUAL' then 1 else 0 end) as number_of_equity_grants_from_third_party
    from {{ ref('stg_deel_public__equities') }}
    group by 1
),

final as (
    select
        -- Dates
        {{ dbt_utils.generate_surrogate_key(['hp.hris_profile_id', 'd.month']) }} as unique_key,
        d.month,

        -- IDs
        hp.hris_profile_id,
        hp.organization_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.address_id,
        hp.slack_user_id,

        -- Strings
        eep.eor_equity_enabled_as_type,

        -- Numbers
        e.total_number_of_equity_grants,
        e.number_of_equity_grants_added_on_platform,
        e.number_of_equity_grants_from_third_party,

        -- Booleans
        max(eep.is_hris_profile_equity_eligible_on_date) as is_hris_profile_equity_eligible_on_date,
        max(eep.is_hris_profile_eor_equity_enabled_on_date) as is_hris_profile_eor_equity_enabled_on_date,
        max(eep.has_active_contract_on_date) as has_active_contract_on_date,
        max(eep.has_active_eor_contract_on_date) as has_active_eor_contract_on_date,
        max(eep.has_multiple_active_eor_contracts_on_date) as has_multiple_active_eor_contracts_on_date,
        max(eep.has_active_non_eor_contracts_on_date) as has_active_non_eor_contracts_on_date,

        -- Timestamps
        hp.activated_at,
        hp.deactivated_at,
        hp.latest_contract_deactivated_at,
        min(equity.created_at) as first_equity_grant_at

    from date_base as d
        inner join hris_profiles_activation_dates as hp
            on d.month between date_trunc('month', date(hp.activated_at)) and coalesce(date_trunc('month', date(hp.deactivated_at)), current_date)
        left join equity_eligible_hris_profiles as eep
            on
                d.month = eep.month
                and hp.hris_profile_id = eep.hris_profile_id
        left join equity_grants as e
            on hp.hris_profile_id = e.hris_profile_id
        left join {{ ref('stg_deel_public__equities') }} as equity
            on hp.hris_profile_id = equity.hris_profile_id
    group by all

)

select *
from final
