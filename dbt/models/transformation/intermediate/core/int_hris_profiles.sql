-- int_hris_profiles.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
) }}

-- Getting all hris profiles
with hris_profiles as (
    select * from {{ ref('stg_deel_public__hris_profiles') }}
),

-- Enriching HRIS Profile data with additional attributes
enriched_hris_profiles as (
    select
        hp.hris_profile_id,
        count(distinct contracts.contract_id) as total_contracts,
        sum(iff(contracts.is_active_now = true, 1, 0)) as total_active_contracts,
        sum(iff(contracts.contract_type_main = 'ic' and contracts.is_active_now = true and contracts.is_shielded, 1, 0))
            as total_active_shield_contracts,
        sum(iff(contracts.contract_type_main = 'eor' and contracts.is_active_now = true, 1, 0)) as total_active_eor_contracts,
        coalesce(
            count(distinct case when contracts.is_active_now = true then contracts.contract_country end) > 1,
            false
        ) as has_active_contracts_from_multiple_countries,
        coalesce(max(contracts.is_contract_misclassification_assesment_eligible), false) as is_hris_profile_misclass_assesment_eligible,
        case
            when max(contracts.is_active_now = true) then null
            else max(contracts.deactivated_at)
        end as latest_contract_deactivated_at,
        -- creating activation dates for hris profiles
        -- If hris_profile start_date is less than the created_at, then start_date, else hris_profile created_at
        iff(hp.start_date < hp.created_at, hp.start_date, hp.created_at) as activated_at,
        -- if latest contract deactivation is more than 6 months ago, deactivate the profile
        case
            when max(contracts.is_active_now = true) then null
            when max(contracts.deactivated_at) + interval '6 months' < current_date then max(contracts.deactivated_at) + interval '6 months'
        end as deactivated_at
    from hris_profiles as hp
        left join {{ ref('int_contracts') }} as contracts
            on hp.hris_profile_id = contracts.hris_profile_id
    group by all
),

manually_approved_equity_grants as (
    select distinct egp.hris_profile_id
    from {{ ref('stg_deel_public__equity_grants') }} as eg
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on eg.equity_grant_profile_id = egp.equity_grant_profile_id
    where
        egp.is_archived = false
        and eg.created_by = 'EQUITY_TEAM'
),

ic_health_insurance as (
    select
        hris_profile_id,
        iff(start_date <= current_date and status != 'INVITED' and cancelled_at is null, true, false) as has_ic_health_insurance --enrollment can be at a future date
    from {{ ref('stg_deel_public__health_insurance_enrollments') }}
    qualify row_number() over (partition by hris_profile_id order by created_at desc) = 1
-- TODO: Qualify will be removed once devs implement a db constraint for hris profile id
),

active_direct_reports as (
    select
        parent_profile.hris_profile_id,
        count(distinct child_profile.hris_profile_id) as active_direct_reports
    from enriched_hris_profiles as child_profile
        inner join {{ ref('int_deel_hr__hris_relationships') }} as rel
            on child_profile.hris_profile_id = rel.child_hris_profile_id
        inner join enriched_hris_profiles as parent_profile
            on rel.parent_hris_profile_id = parent_profile.hris_profile_id
    where
        rel.is_default
        and child_profile.total_active_contracts > 0
    group by all
),

direct_reports_count as (
    select * from {{ ref('stg_deel_public__hris_profile_static') }}
),

active_managers as (
    select
        child_profile.hris_profile_id,
        count(distinct parent_profile.hris_profile_id) as active_managers
    from enriched_hris_profiles as parent_profile
        inner join {{ ref('int_deel_hr__hris_relationships') }} as rel
            on parent_profile.hris_profile_id = rel.parent_hris_profile_id
        inner join enriched_hris_profiles as child_profile
            on rel.child_hris_profile_id = child_profile.hris_profile_id
    where
        rel.is_default
        and parent_profile.total_active_contracts > 0
    group by all
),

department as (
    select
        hpro.hris_profile_id,
        boolor_agg(ht.hris_team_name is not null) as is_department_filled
    from hris_profiles as hpro
        left join {{ ref('stg_deel_public__hris_positions') }} as hp
            on hpro.hris_profile_oid = hp.hris_profile_id
        left join {{ ref('stg_deel_public__hris_teams') }} as ht
            on hp.hris_team_id = ht.hris_team_id
        left join {{ ref('stg_deel_public__hris_org_structures') }} as hos
            on
                ht.hris_org_structure_id = hos.hris_org_structure_id
                and hos.org_structure_type = 'DEPARTMENT'
    group by all
),

final as (
    select
        -- IDs
        hp.hris_profile_id,
        hp.organization_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.address_id,
        hp.slack_user_id,
        hp.external_id,

        -- Strings
        hp.first_name,
        hp.middle_name,
        hp.last_name,
        hp.country,
        hp.state,
        hp.email,
        hp.work_email,
        hp.nationality,
        equity.enabled_as_type as eor_equity_enabled_as_type,
        ma.assessment_status as missclassification_status,
        ma.misclassification_assessment_result,
        hp.app_experience,
        coalesce(adr.active_direct_reports, 0) as active_direct_reports,
        eep.onboarding_source as equity_onboarding_source,
        coalesce(adr.active_direct_reports, 0) as direct_reports_with_active_contracts_count,
        coalesce(drc.direct_reports_count, 0) as direct_reports_count,

        -- Booleans
        iff(ehp.total_active_contracts > 0, true, false) as is_hris_profile_active,
        iff(ehp.total_active_eor_contracts = 1, true, false) as has_active_eor_contract,
        iff(ehp.total_active_eor_contracts > 1, true, false) as has_multiple_active_eor_contracts,
        iff(ehp.total_active_contracts > 0 and ehp.total_active_eor_contracts = 0, true, false) as has_active_non_eor_contracts,
        ehp.has_active_contracts_from_multiple_countries,
        case
            -- profiles with only shield contracts are never equity eligible
            when ehp.total_active_shield_contracts > 0 and ehp.total_active_shield_contracts = ehp.total_active_contracts then false
            -- profiles without any eor contracts are eligible
            when ehp.total_active_contracts > 0 and ehp.total_active_eor_contracts = 0 then true
            -- profiles with eor contracts that are not enabled is not equity eligible
            when ehp.total_active_eor_contracts > 0 and equity.is_enabled then true
            else false
        end as is_hris_profile_equity_eligible,
        iff(equity.is_enabled, true, false) as is_hris_profile_eor_equity_enabled,
        iff(maeg.hris_profile_id is not null, true, false) as has_approved_master_equity_grant,
        ehp.is_hris_profile_misclass_assesment_eligible,
        iff(ma.hris_profile_id is not null, true, false) as has_misclassification_assessment,
        iff(hp.app_experience = 'LIGHTWEIGHT', true, false) as is_app_experience_lightweight,
        hie.has_ic_health_insurance,
        iff(coalesce(adr.active_direct_reports, 0) > 0, true, false) as has_active_direct_reports,
        iff(coalesce(drc.direct_reports_count, 0) > 0, true, false) as has_direct_reports,
        iff(coalesce(am.active_managers, 0) > 0, true, false) as has_active_manager,
        d.is_department_filled,

        -- Dates
        hp.date_of_birth,
        hp.start_date,

        -- Timestamps
        ehp.latest_contract_deactivated_at,
        ehp.activated_at,
        ehp.deactivated_at,
        equity.enabled_at as equity_enabled_at,
        equity.disabled_at as equity_disabled_at,
        hp.created_at,
        hp.updated_at

    from hris_profiles as hp
        left join enriched_hris_profiles as ehp
            on hp.hris_profile_id = ehp.hris_profile_id
        left join {{ ref('stg_deel_public__worker_misclassification_assessments') }} as ma
            on hp.hris_profile_id = ma.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as equity
            on hp.hris_profile_id = equity.hris_profile_id
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as eep
            on hp.hris_profile_id = eep.hris_profile_id
        left join ic_health_insurance as hie
            on hp.hris_profile_id = hie.hris_profile_id
        left join manually_approved_equity_grants as maeg
            on hp.hris_profile_id = maeg.hris_profile_id
        left join active_direct_reports as adr
            on hp.hris_profile_id = adr.hris_profile_id
        left join active_managers as am
            on hp.hris_profile_id = am.hris_profile_id
        left join department as d
            on hp.hris_profile_id = d.hris_profile_id
        left join direct_reports_count as drc
            on hp.hris_profile_id = drc.hris_profile_id
)

select *
from final
