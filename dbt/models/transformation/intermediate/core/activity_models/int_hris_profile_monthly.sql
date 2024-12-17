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

-- Getting active hris profiles where the hris profile has at least one contract is active
active_hris_profiles as (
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
    from hris_profiles as hp
        inner join {{ ref('int_contract_activity_daily') }} as i
            on hp.hris_profile_id = i.hris_profile_id
    where i.is_active_on_date = true
    group by 1, 2
),

hris_profiles_w_activity_information as (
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

        iff(
            c.month between date_trunc('month', egp.created_at)
            and coalesce(date_trunc('month', egp.archived_at), current_date), true, false
        ) as has_approved_master_equity_grant_on_date,
        hp.eor_equity_enabled_as_type,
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
    from hris_profiles as hp
        left join active_hris_profiles as c
            on hp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as e
            on hp.hris_profile_id = e.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on hp.hris_profile_id = egp.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grants') }} as eg
            on eg.equity_grant_profile_id = egp.equity_grant_profile_id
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
        hpai.eor_equity_enabled_as_type,

        -- Numbers
        count(distinct equity.equity_id) as total_number_of_equity_grants,
        sum(case when equity.source = 'MANUAL' then 1 else 0 end) as number_of_equity_grants_added_on_platform,
        sum(case when equity.source != 'MANUAL' then 1 else 0 end) as number_of_equity_grants_from_third_party,

        -- Booleans
        max(coalesce(hpai.is_hris_profile_equity_eligible_on_date, 0)) as is_hris_profile_equity_eligible_on_date,
        max(coalesce(hpai.is_hris_profile_eor_equity_enabled_on_date, 0)) as is_hris_profile_eor_equity_enabled_on_date,
        max(coalesce(hpai.has_approved_master_equity_grant_on_date, 0)) as has_approved_master_equity_grant_on_date,
        max(coalesce(hpai.has_active_contract_on_date, 0)) as has_active_contract_on_date,
        max(coalesce(hpai.has_active_eor_contract_on_date, 0)) as has_active_eor_contract_on_date,
        max(coalesce(hpai.has_multiple_active_eor_contracts_on_date, 0)) as has_multiple_active_eor_contracts_on_date,
        max(coalesce(hpai.has_active_non_eor_contracts_on_date, 0)) as has_active_non_eor_contracts_on_date,
        max(coalesce(hpai.has_active_gp_contract_on_date, 0)) as has_active_gp_contract_on_date,
        max(coalesce(hpai.has_active_ic_contract_on_date, 0)) as has_active_ic_contract_on_date,
        max(coalesce(hpai.has_active_shield_contract_on_date, 0)) as has_active_shield_contract_on_date,
        max(coalesce(hpai.has_active_peo_contract_on_date, 0)) as has_active_peo_contract_on_date,
        max(coalesce(hpai.has_active_hris_contract_on_date, 0)) as has_active_hris_contract_on_date,

        -- Timestamps
        hp.activated_at,
        hp.deactivated_at,
        hp.latest_contract_deactivated_at,
        min(equity.created_at) as first_equity_grant_at

    from date_base as d
        inner join hris_profiles as hp
            on d.month between date_trunc('month', date(hp.activated_at)) and coalesce(date_trunc('month', date(hp.deactivated_at)), current_date)
        left join hris_profiles_w_activity_information as hpai
            on
                d.month = hpai.month
                and hp.hris_profile_id = hpai.hris_profile_id
        left join {{ ref('stg_deel_public__equities') }} as equity
            on
                d.month between date_trunc('month', date(equity.created_at)) and current_date
                and hp.hris_profile_id = equity.hris_profile_id
    group by all
)

select *
from final
