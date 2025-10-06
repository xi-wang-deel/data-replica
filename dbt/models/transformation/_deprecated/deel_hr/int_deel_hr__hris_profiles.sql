-- int_deel_hr__hris_profiles.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly'],
    enabled = false
) }}

with active_hris_profiles as (
    select hp.hris_profile_id
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        inner join {{ ref('int_contracts') }} as i
            on hp.hris_profile_id = i.hris_profile_id
    where i.is_active_now
),

equity_enabled_eor_profiles as (
    select
        ahp.hris_profile_id,
        iff(eep.hris_profile_id is null, false, true) as is_equity_enabled_eor_profile,
        eep.enabled_as_type as eor_equity_enabled_as_type,
        eep.is_enabled as is_eor_equity_enabled,
        eep.enabled_at as eor_equity_enabled_at,
        eep.disabled_at as eor_equity_disabled_at,
        eep.created_at as eor_equity_created_at
    from active_hris_profiles as ahp
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as eep
            on ahp.hris_profile_id = eep.hris_profile_id
        left join {{ ref('int_contracts') }} as c
            on ahp.hris_profile_id = c.hris_profile_id
    where c.contract_type_main = 'eor'
),

equity_eligible_contracts as (
    select
        ahp.hris_profile_id,
        c.contract_id,
        case
            when c.is_shielded then false
            when not eeep.is_equity_enabled_eor_profile then false
            else true
        end as equity_contract_equity_eligible
    from active_hris_profiles as ahp -- only profiles that have at least 1 active contract can be eligible
        inner join {{ ref('int_contracts') }} as c
            on ahp.hris_profile_id = c.hris_profile_id
        left join equity_enabled_eor_profiles as eeep
            on ahp.hris_profile_id = eeep.hris_profile_id
),

equity_eligible_profiles as (
    select
        hp.hris_profile_id,
        coalesce(max(eec.equity_contract_equity_eligible), false) as is_hris_profile_equity_eligible
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join equity_eligible_contracts as eec
            on hp.hris_profile_id = eec.hris_profile_id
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
    from {{ ref('stg_deel_public__hris_profiles') }} as hp -- only profiles that have at least 1 ic active contract can be eligible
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
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join misclassification_assessment_eligible_contracts as maec
            on hp.hris_profile_id = maec.hris_profile_id
    group by 1
),

final as (
    select distinct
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
        ma.assessment_status as missclassification_status,
        ma.misclassification_assessment_result,
        eeep.eor_equity_enabled_as_type,

        -- Booleans
        iff(ahp.hris_profile_id is not null, true, false) as is_hris_profile_active,
        eep.is_hris_profile_equity_eligible,
        eeep.is_eor_equity_enabled,
        maep.is_hris_profile_misclass_assesment_eligible,
        iff(ma.hris_profile_id is not null, true, false) as has_misclassification_assessment,
        eeep.is_equity_enabled_eor_profile,
        iff(e.source is not null and e.source = 'manual', true, false) as has_manual_equity,
        iff(e.source is not null and e.source = 'carta', true, false) as has_equity_from_carta,

        -- Dates
        hp.date_of_birth,
        hp.start_date,

        -- Timestamps
        eeep.eor_equity_enabled_at,
        eeep.eor_equity_disabled_at,
        eeep.eor_equity_created_at,
        hp.created_at,
        hp.updated_at


    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join active_hris_profiles as ahp
            on hp.hris_profile_id = ahp.hris_profile_id
        left join equity_eligible_profiles as eep
            on hp.hris_profile_id = eep.hris_profile_id
        left join misclassification_assesment_eligible_profiles as maep
            on hp.hris_profile_id = maep.hris_profile_id
        left join {{ ref('stg_deel_public__worker_misclassification_assessments') }} as ma
            on hp.hris_profile_id = ma.hris_profile_id
        left join equity_enabled_eor_profiles as eeep
            on hp.hris_profile_id = eeep.hris_profile_id
        left join {{ ref('int_equities') }} as e
            on ahp.hris_profile_id = e.hris_profile_id
)

select *
from final
