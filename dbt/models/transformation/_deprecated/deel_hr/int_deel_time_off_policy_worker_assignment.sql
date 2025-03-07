-- int_deel_time_off_policy_worker_assignment

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily'],
    enabled = false
  )
}}


with by_profile as (
    select
        pl.policy_id,
        pl.uid as policy_uid,
        p.time_off_profile_id as profile_id,
        p.uid as profile_uid,
        e.time_off_employment_id as employment_id,
        e.uid as employment_uid,
        (e.end_date is null or e.end_date > current_date) and not e.is_ended as is_profile_active,
        p.hris_profile_id,
        pl.organization_id,
        e.contract_id,
        e.worker_type,
        e.country,
        e.state,
        e.start_date,
        e.end_date,
        e.accrual_start_date,
        e.request_start_date,
        e.part_time_percentage,
        e.is_ended
    from {{ ref('stg_deel_time_off__policies') }} as pl
        inner join {{ ref('stg_deel_time_off__policy_worker_types') }} as pw on pl.policy_id = pw.policy_id
        inner join
            {{ ref('stg_deel_time_off__policy_adopters') }} as pla
            on pl.policy_id = pla.policy_id and pla.adopter_type = 'PROFILE'
        inner join
            {{ ref('stg_deel_time_off__profiles') }} as p
            on pl.organization_id = p.organization_id and p.hris_profile_id is not null and p.client_profile_id is null and pla.adopter_id = p.uid
        inner join
            {{ ref('stg_deel_time_off__employments') }} as e
            on p.time_off_profile_id = e.profile_id and e.status = 'PRIMARY' and pw.worker_type = e.worker_type
),

by_organization as (
    select
        pl.policy_id,
        pl.uid as policy_uid,
        p.time_off_profile_id as profile_id,
        p.uid as profile_uid,
        e.time_off_employment_id as employment_id,
        e.uid as employment_uid,
        (e.end_date is null or e.end_date > current_date) and not e.is_ended as is_profile_active,
        p.hris_profile_id,
        pl.organization_id,
        e.contract_id,
        e.worker_type,
        e.country,
        e.state,
        e.start_date,
        e.end_date,
        e.accrual_start_date,
        e.request_start_date,
        e.part_time_percentage,
        e.is_ended
    from {{ ref('stg_deel_time_off__policies') }} as pl
        inner join {{ ref('stg_deel_time_off__policy_worker_types') }} as pw on pl.policy_id = pw.policy_id
        inner join
            {{ ref('stg_deel_time_off__policy_adopters') }} as pla
            on pl.policy_id = pla.policy_id and pla.adopter_type = 'ORGANIZATION'
        inner join
            {{ ref('stg_deel_time_off__profiles') }} as p
            on
                pl.organization_id = p.organization_id
                and p.hris_profile_id is not null
                and p.client_profile_id is null
                and pla.adopter_id::integer = p.organization_id
        inner join
            {{ ref('stg_deel_time_off__employments') }} as e
            on p.time_off_profile_id = e.profile_id and e.status = 'PRIMARY' and pw.worker_type = e.worker_type
),

by_country as (
    select
        pl.policy_id,
        pl.uid as policy_uid,
        p.time_off_profile_id as profile_id,
        p.uid as profile_uid,
        e.time_off_employment_id as employment_id,
        e.uid as employment_uid,
        (e.end_date is null or e.end_date > current_date) and not e.is_ended as is_profile_active,
        p.hris_profile_id,
        pl.organization_id,
        e.contract_id,
        e.worker_type,
        e.country,
        e.state,
        e.start_date,
        e.end_date,
        e.accrual_start_date,
        e.request_start_date,
        e.part_time_percentage,
        e.is_ended
    from {{ ref('stg_deel_time_off__policies') }} as pl
        inner join {{ ref('stg_deel_time_off__policy_worker_types') }} as pw on pl.policy_id = pw.policy_id
        inner join
            {{ ref('stg_deel_time_off__policy_adopters') }} as pla
            on pl.policy_id = pla.policy_id and pla.adopter_type = 'COUNTRY'
        inner join
            {{ ref('stg_deel_time_off__profiles') }} as p
            on pl.organization_id = p.organization_id and p.hris_profile_id is not null and p.client_profile_id is null
        inner join
            {{ ref('stg_deel_time_off__employments') }} as e
            on
                p.time_off_profile_id = e.profile_id
                and e.status = 'PRIMARY'
                and pw.worker_type = e.worker_type
                and pla.adopter_id::text = e.country::text
),

by_state as (
    select
        pl.policy_id,
        pl.uid as policy_uid,
        p.time_off_profile_id as profile_id,
        p.uid as profile_uid,
        e.time_off_employment_id as employment_id,
        e.uid as employment_uid,
        (e.end_date is null or e.end_date > current_date) and not e.is_ended as is_profile_active,
        p.hris_profile_id,
        pl.organization_id,
        e.contract_id,
        e.worker_type,
        e.country,
        e.state,
        e.start_date,
        e.end_date,
        e.accrual_start_date,
        e.request_start_date,
        e.part_time_percentage,
        e.is_ended
    from {{ ref('stg_deel_time_off__policies') }} as pl
        inner join {{ ref('stg_deel_time_off__policy_worker_types') }} as pw on pl.policy_id = pw.policy_id
        inner join
            {{ ref('stg_deel_time_off__policy_adopters') }} as pla
            on pl.policy_id = pla.policy_id and pla.adopter_type = 'STATE'
        inner join
            {{ ref('stg_deel_time_off__profiles') }} as p
            on pl.organization_id = p.organization_id and p.hris_profile_id is not null and p.client_profile_id is null
        inner join
            {{ ref('stg_deel_time_off__employments') }} as e
            on
                p.time_off_profile_id = e.profile_id
                and e.status = 'PRIMARY'
                and pw.worker_type = e.worker_type
                and pla.adopter_id::text = concat(e.country, '-', e.state)
),

adopter_unions as (
    select
        by_profile.policy_id,
        by_profile.policy_uid,
        by_profile.profile_id,
        by_profile.profile_uid,
        by_profile.employment_id,
        by_profile.employment_uid,
        by_profile.is_profile_active,
        by_profile.hris_profile_id,
        by_profile.organization_id,
        by_profile.contract_id,
        by_profile.worker_type,
        by_profile.country,
        by_profile.state,
        by_profile.start_date,
        by_profile.end_date,
        by_profile.accrual_start_date,
        by_profile.request_start_date,
        by_profile.part_time_percentage,
        by_profile.is_ended
    from by_profile
    union
    select
        by_organization.policy_id,
        by_organization.policy_uid,
        by_organization.profile_id,
        by_organization.profile_uid,
        by_organization.employment_id,
        by_organization.employment_uid,
        by_organization.is_profile_active,
        by_organization.hris_profile_id,
        by_organization.organization_id,
        by_organization.contract_id,
        by_organization.worker_type,
        by_organization.country,
        by_organization.state,
        by_organization.start_date,
        by_organization.end_date,
        by_organization.accrual_start_date,
        by_organization.request_start_date,
        by_organization.part_time_percentage,
        by_organization.is_ended
    from by_organization
    union
    select
        by_country.policy_id,
        by_country.policy_uid,
        by_country.profile_id,
        by_country.profile_uid,
        by_country.employment_id,
        by_country.employment_uid,
        by_country.is_profile_active,
        by_country.hris_profile_id,
        by_country.organization_id,
        by_country.contract_id,
        by_country.worker_type,
        by_country.country,
        by_country.state,
        by_country.start_date,
        by_country.end_date,
        by_country.accrual_start_date,
        by_country.request_start_date,
        by_country.part_time_percentage,
        by_country.is_ended
    from by_country
    union
    select
        by_state.policy_id,
        by_state.policy_uid,
        by_state.profile_id,
        by_state.profile_uid,
        by_state.employment_id,
        by_state.employment_uid,
        by_state.is_profile_active,
        by_state.hris_profile_id,
        by_state.organization_id,
        by_state.contract_id,
        by_state.worker_type,
        by_state.country,
        by_state.state,
        by_state.start_date,
        by_state.end_date,
        by_state.accrual_start_date,
        by_state.request_start_date,
        by_state.part_time_percentage,
        by_state.is_ended
    from by_state
),

final as (
    select
        au.policy_id,
        au.policy_uid,
        au.profile_id,
        au.profile_uid,
        au.employment_id,
        au.employment_uid,
        au.is_profile_active,
        au.hris_profile_id as hris_profile_oid,
        au.organization_id,
        au.contract_id as contract_oid,
        au.worker_type,
        au.country,
        au.state,
        au.start_date as employment_start_date,
        au.end_date as employment_end_date,
        au.accrual_start_date,
        au.request_start_date,
        au.part_time_percentage,
        au.is_ended
    from adopter_unions as au
    where
        not (exists (
            select 1
            from {{ ref('stg_deel_time_off__policy_adopter_exceptions') }} as plae
            where
                plae.policy_id = au.policy_id
                and plae.adopter_type = 'PROFILE'
                and plae.adopter_id::string = au.profile_uid::string
        ))
        and (au.country is null or not (exists (
            select 1
            from {{ ref('stg_deel_time_off__policy_adopter_exceptions') }} as plae
            where
                plae.policy_id = au.policy_id
                and plae.adopter_type = 'COUNTRY'
                and plae.adopter_id::text = au.country::text
        )))
        and (concat(au.country, '-', au.state) is null or not (exists (
            select 1
            from {{ ref('stg_deel_time_off__policy_adopter_exceptions') }} as plae
            where
                plae.policy_id = au.policy_id
                and plae.adopter_type = 'STATE'
                and plae.adopter_id::text = concat(au.country, '-', au.state)
        )))
)

select
    {{ dbt_utils.generate_surrogate_key(['policy_id', 'contract_oid']) }}
        as policy_worker_assignment_id,
    *
from final
