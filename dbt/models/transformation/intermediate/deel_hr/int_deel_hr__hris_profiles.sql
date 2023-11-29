-- int_deel_hr__hris_profiles.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with active_hris_profiles as (
    select hp.hris_profile_id
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        inner join {{ ref('int_contracts') }} as i
            on hp.hris_profile_id = i.hris_profile_id
    where i.is_active_now
),

equity_eligible_profiles as (
    select
        ahp.hris_profile_id,
        case
            when
                (max(c.is_shielded) and count(distinct c.contract_type_main) = 1)
                or (max(c.contract_type_main = 'eor') and eep.hris_profile_id is null) then false
            when
                max(c.is_shielded) and count(distinct c.contract_type_group) = 1
                and (max(c.contract_type_main = 'eor') and eep.hris_profile_id is null) then false
            else true
        end as is_hris_profile_equity_eligible
    from active_hris_profiles as ahp -- only profiles that have at least 1 active contract can be eligible
        left join {{ ref('int_contracts') }} as c
            on ahp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__equity_enabled_profiles') }} as eep
            on c.hris_profile_id = eep.hris_profile_id
    group by ahp.hris_profile_id, eep.hris_profile_id
),

final as (
    select distinct
        -- IDs
        hp.hris_profile_id,
        hp.organization_id,
        hp.oid,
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

        -- Boeleans
        iff(ahp.hris_profile_id is not null, true, false) as is_hris_profile_active,
        iff(eep.is_hris_profile_equity_eligible is null, false, eep.is_hris_profile_equity_eligible) as is_hris_profile_equity_eligible,

        -- Dates
        hp.date_of_birth,
        hp.start_date,

        -- Timestamps
        hp.created_at,
        hp.updated_at


    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join active_hris_profiles as ahp
            on hp.hris_profile_id = ahp.hris_profile_id
        left join equity_eligible_profiles as eep
            on hp.hris_profile_id = eep.hris_profile_id
)

select *
from final
