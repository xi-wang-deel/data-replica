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

-- Getting active hris profiles where the hris profile has at least one contract is active
active_hris_profiles as (
    select
        hp.hris_profile_id,
        count(i.contract_id) as total_active_contracts,
        sum(iff(i.contract_type_main = 'ic' and i.is_shielded, 1, 0)) as total_shield_contracts,
        sum(iff(i.contract_type_main = 'eor', 1, 0)) as total_eor_contracts
    from hris_profiles as hp
        inner join {{ ref('int_contracts') }} as i
            on hp.hris_profile_id = i.hris_profile_id
    where i.is_active_now
    group by 1
),

-- Getting hris profiles that are equity eligible
equity_eligible_hris_profiles as (
    select
        hp.hris_profile_id,
        case
            -- profiles with only shield contracts are never equity eligible
            when c.total_shield_contracts > 0 and c.total_active_contracts = 0 then false
            -- profiles without any eor contracts are eligible
            when c.total_active_contracts > 0 and c.total_eor_contracts = 0 then true
            -- profiles with eor contracts that are not enabled is not equity eligible
            when c.total_eor_contracts > 0 and e.is_enabled then true
            else false
        end as is_hris_profile_equity_eligible,
        iff(e.is_enabled, true, false) as is_hris_profile_eor_equity_enabled,
        e.enabled_as_type as eor_equity_enabled_as_type,
        iff(c.total_eor_contracts = 1, true, false) as has_active_eor_contract,
        iff(c.total_eor_contracts > 1, true, false) as has_multiple_active_eor_contracts,
        iff(c.total_active_contracts > 0 and c.total_eor_contracts = 0, true, false) as has_active_non_eor_contracts
    from hris_profiles as hp
        left join active_hris_profiles as c
            on hp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as e
            on hp.hris_profile_id = e.hris_profile_id
),

-- profiles with more 1 active contract in multiple countries
hris_profiles_mutliple_contract_countries as (
    select
        hp.hris_profile_id,
        coalesce(count(distinct case when c.is_active_now = true then c.country end) > 1, false) as has_active_contracts_from_multiple_countries
    from hris_profiles as hp
        inner join {{ ref('int_contracts') }} as c
            on hp.hris_profile_id = c.hris_profile_id
    group by 1
),

misclassification_assessment_eligible_contracts as (
    select
        hp.hris_profile_id,
        c.contract_id,
        case
            when c.is_shielded then false
            when c.ic_is_premium_active then false
            else true
        end as is_contract_misclassification_assesment_eligible
    from hris_profiles as hp -- only profiles that have at least 1 ic active contract can be eligible
        inner join {{ ref('int_contracts') }} as c
            on hp.hris_profile_id = c.hris_profile_id
    where
        c.is_active_now
        and c.contract_type_main = 'ic'

),

misclassification_assesment_eligible_profiles as (
    select
        hp.hris_profile_id,
        coalesce(max(maec.is_contract_misclassification_assesment_eligible), false) as is_hris_profile_misclass_assesment_eligible
    from hris_profiles as hp
        left join misclassification_assessment_eligible_contracts as maec
            on hp.hris_profile_id = maec.hris_profile_id
    group by 1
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

        -- Strings
        hp.first_name,
        hp.middle_name,
        hp.last_name,
        hp.country,
        hp.state,
        hp.email,
        hp.work_email,
        hp.nationality,
        eep.eor_equity_enabled_as_type,
        ma.assessment_status as missclassification_status,
        ma.misclassification_assessment_result,

        -- Booleans
        iff(ahp.hris_profile_id is not null, true, false) as is_hris_profile_active,
        eep.has_active_eor_contract,
        eep.has_multiple_active_eor_contracts,
        eep.has_active_non_eor_contracts,
        cc.has_active_contracts_from_multiple_countries,
        eep.is_hris_profile_equity_eligible,
        eep.is_hris_profile_eor_equity_enabled,
        maep.is_hris_profile_misclass_assesment_eligible,
        iff(ma.hris_profile_id is not null, true, false) as has_misclassification_assessment,

        -- Dates
        hp.date_of_birth,
        hp.start_date,

        -- Timestamps
        hp.created_at,
        hp.updated_at

    from hris_profiles as hp
        left join active_hris_profiles as ahp
            on hp.hris_profile_id = ahp.hris_profile_id
        left join misclassification_assesment_eligible_profiles as maep
            on hp.hris_profile_id = maep.hris_profile_id
        left join {{ ref('stg_deel_public__worker_misclassification_assessments') }} as ma
            on hp.hris_profile_id = ma.hris_profile_id
        left join equity_eligible_hris_profiles as eep
            on hp.hris_profile_id = eep.hris_profile_id
        left join hris_profiles_mutliple_contract_countries as cc
            on hp.hris_profile_id = cc.hris_profile_id
)

select *
from final
