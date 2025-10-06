-- int_hris_profile_monthly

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
    from {{ ref('int_date') }}
    where
        date <= current_date()
    {% if is_incremental() %} --noqa
            and date >= (select max(month) - interval '1 month' from {{ this }})
    {% endif %} --noqa
),

-- getting all hris profiles
hris_profiles as (
    select *
    from {{ ref('int_hris_profiles') }}
),

base_hris_profiles_monthly as (
    select
        hp.hris_profile_id,
        d.month
    from date_base as d
        left join hris_profiles as hp
            on
                d.month between date_trunc('month', date(hp.activated_at))
                and coalesce(date_trunc('month', date(hp.deactivated_at)), current_date)
),

-- getting active hris profiles where the hris profile has at least one contract is active
active_hris_profiles_monthly as (
    select
        date_trunc('month', i.date) as month,
        i.hris_profile_id,
        count(distinct i.contract_id) as total_active_contracts,
        count(distinct case when i.contract_type_main = 'ic' and i.is_shielded then i.contract_id end) as total_active_shield_contracts,
        count(distinct case when i.contract_type_main = 'ic' then i.contract_id end) as total_active_ic_contracts,
        count(distinct case when i.contract_type_main = 'eor' then i.contract_id end) as total_active_eor_contracts,
        count(distinct case when i.contract_type_main = 'gp' then i.contract_id end) as total_active_gp_contracts,
        count(distinct case when i.contract_type_main = 'peo' then i.contract_id end) as total_active_peo_contracts,
        count(distinct case when i.contract_type_main = 'hris' then i.contract_id end) as total_active_hris_contracts,
        count(distinct case when i.contract_type_main = 'cmod' then i.contract_id end) as total_active_cmod_contracts
    from {{ ref('int_contract_activity_daily') }} as i
    where i.is_active_on_date = true
    group by 1, 2
),

active_hris_profiles_monthly_w_activity_information as (
    select
        base.month,
        base.hris_profile_id,
        lower(iff(egp.hris_profile_id is not null, coalesce(egp.onboarding_source, 'admin_onboarding'), null)) as equity_onboarding_source,
        case
            -- clauses rely on execution order in terms of priority
            -- profiles with only shield contracts are never equity eligible
            when c.total_active_shield_contracts > 0 and c.total_active_contracts = 0 then false
            -- profiles without any eor contracts are eligible by default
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
        -- checking if the hris profile has an master equity grant approved by a Deel admin
        boolor_agg(
            iff(
                c.month between date_trunc('month', eg.created_at)
                and coalesce(date_trunc('month', eg.archived_at), current_date)
                and eg.created_by = 'EQUITY_TEAM', true, false
            )
        ) as has_approved_master_equity_grant_on_date,
        iff(coalesce(c.total_active_contracts, 0) >= 1, true, false) as has_active_contract_on_date,
        iff(coalesce(c.total_active_eor_contracts, 0) >= 1, true, false) as has_active_eor_contract_on_date,
        iff(coalesce(c.total_active_gp_contracts, 0) >= 1, true, false) as has_active_gp_contract_on_date,
        iff(coalesce(c.total_active_ic_contracts, 0) >= 1, true, false) as has_active_ic_contract_on_date,
        iff(coalesce(c.total_active_shield_contracts, 0) >= 1, true, false) as has_active_shield_contract_on_date,
        iff(coalesce(c.total_active_peo_contracts, 0) >= 1, true, false) as has_active_peo_contract_on_date,
        iff(coalesce(c.total_active_hris_contracts, 0) >= 1, true, false) as has_active_hris_contract_on_date,
        iff(coalesce(c.total_active_eor_contracts, 0) > 1, true, false) as has_multiple_active_eor_contracts_on_date,
        iff(coalesce(c.total_active_contracts, 0) > 0 and coalesce(c.total_active_eor_contracts, 0) = 0, true, false)
            as has_active_non_eor_contracts_on_date

    from base_hris_profiles_monthly as base
        left join active_hris_profiles_monthly as c on base.month = c.month and base.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as e
            on c.hris_profile_id = e.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on c.hris_profile_id = egp.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grants') }} as eg
            on egp.equity_grant_profile_id = eg.equity_grant_profile_id
    group by all
),

-- getting equity grants types that are sourced differently
equity_grants_hris_monthly as (
    select
        hpm.hris_profile_id,
        hpm.month,
        count(distinct eq.equity_grant_id) as total_number_of_equity_grants,
        sum(case when eq.source = 'MANUAL' then 1 else 0 end) as number_of_equity_grants_added_on_platform,
        sum(case when eq.source != 'MANUAL' then 1 else 0 end) as number_of_equity_grants_from_third_party,
        min(eq.created_at) as first_equity_grant_at
    from base_hris_profiles_monthly as hpm
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on hpm.hris_profile_id = egp.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grants') }} as eq
            on
                egp.equity_grant_profile_id = eq.equity_grant_profile_id
                and hpm.month between date_trunc('month', date(eq.created_at)) and current_date
    group by 1, 2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hpm.hris_profile_id', 'hpm.month']) }} as unique_key,
        hpm.month,
        hpm.hris_profile_id,
        hp.organization_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.address_id,
        hp.slack_user_id,
        ahpm.equity_onboarding_source,
        hp.eor_equity_enabled_as_type,
        eq.total_number_of_equity_grants,
        eq.number_of_equity_grants_added_on_platform,
        eq.number_of_equity_grants_from_third_party,
        ahpm.is_hris_profile_equity_eligible_on_date,
        ahpm.is_hris_profile_eor_equity_enabled_on_date,
        ahpm.has_approved_master_equity_grant_on_date,
        ahpm.has_active_contract_on_date,
        ahpm.has_active_eor_contract_on_date,
        ahpm.has_multiple_active_eor_contracts_on_date,
        ahpm.has_active_non_eor_contracts_on_date,
        ahpm.has_active_gp_contract_on_date,
        ahpm.has_active_ic_contract_on_date,
        ahpm.has_active_shield_contract_on_date,
        ahpm.has_active_peo_contract_on_date,
        ahpm.has_active_hris_contract_on_date,
        hp.activated_at,
        hp.deactivated_at,
        hp.latest_contract_deactivated_at,
        eq.first_equity_grant_at

    from base_hris_profiles_monthly as hpm
        left join active_hris_profiles_monthly_w_activity_information as ahpm
            on hpm.hris_profile_id = ahpm.hris_profile_id and hpm.month = ahpm.month
        left join equity_grants_hris_monthly as eq
            on hpm.hris_profile_id = eq.hris_profile_id and hpm.month = eq.month
        left join hris_profiles as hp on hpm.hris_profile_id = hp.hris_profile_id
)

select *
from final
