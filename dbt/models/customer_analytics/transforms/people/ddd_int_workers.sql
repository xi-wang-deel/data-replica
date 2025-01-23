-- ddd_int_workers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    )
}}

with direct_managers as (
    select
        hr.child_hris_profile_id as hris_profile_id,
        hr.parent_hris_profile_id as manager_hris_profile_id
    from {{ ref('stg_deel_public__hris_relationships') }} as hr
    where
        hr.child_hris_profile_id is not null
        and hr.parent_hris_profile_id is not null
    qualify row_number() over (partition by hr.child_hris_profile_id order by hr.created_at desc) = 1
),

hris_custom_fields as (
    select
        hris_profile_id,
        custom_fields
    from {{ ref('ddd_int_custom_fields') }}
    where type = 'hris_profile'
),

hris_profiles as ( -- Get spine of all HRIS profiles
    select
        hp.hris_profile_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.organization_id,
        org.organization_uuid,
        hp.address_id,
        hp.worker_id,
        hp.zavvy_company_user_id,
        hp.external_id,

        hp.first_name as legal_first_name,
        hp.middle_name as legal_middle_name,
        hp.last_name as legal_last_name,
        concat(hp.preferred_first_name, ' ', hp.preferred_last_name) as full_name,
        hp.preferred_first_name,
        hp.preferred_last_name,
        hp.preferred_name,
        dm.manager_hris_profile_id,
        manager_information.hris_profile_oid as manager_hris_profile_oid,
        manager_information.preferred_first_name as manager_first_name,
        manager_information.preferred_last_name as manager_last_name,
        manager_information.preferred_name as manager_preferred_name,
        manager_information.work_email as manager_work_email,
        manager_information.worker_id as manager_worker_id,

        hp.date_of_birth,
        hp.country as hp_country,
        hp.nationality,
        hp.state,
        hp.email,
        hp.work_email,
        hp.start_date,
        hp.created_at

    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join direct_managers as dm
            on hp.hris_profile_id = dm.hris_profile_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as manager_information
            on dm.manager_hris_profile_id = manager_information.hris_profile_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on hp.organization_id = org.organization_id
),

final as ( -- Get all HRIS employments for Deel HRIS Profiles + add additional attributes
    select
        hp.hris_profile_oid as deel_people_id,
        hp.hris_profile_id,
        hp.user_id,
        hp.organization_id,
        hp.organization_uuid,
        hp.address_id,
        hp.worker_id,
        hp.zavvy_company_user_id,
        hp.external_id,
        c.hris_employment_id,
        c.contract_oid,
        c.team_id,
        c.client_legal_entity_id,
        c.contract_id,
        hp.manager_hris_profile_oid as manager_deel_people_id,
        hp.manager_worker_id,
        p.profile_id,

        c.job_title,
        c.contract_name,
        c.seniority_level,
        c.worker_status,
        c.contract_state,
        c.contract_country,
        c.first_work_date as contract_start_date,
        c.termination_end_date,
        c.end_date,
        c.created_at as contract_created_at,
        c.contract_type,
        c.contract_type_main,
        c.status as contract_status,
        c.pdf as contract_url,
        c.description as contract_scope,

        -- HRIS Profile Details
        hp.legal_first_name,
        hp.legal_middle_name,
        hp.legal_last_name,
        hp.full_name,
        hp.preferred_first_name,
        hp.preferred_last_name,
        hp.preferred_name,
        hp.manager_first_name,
        hp.manager_last_name,
        hp.manager_preferred_name,
        hp.manager_work_email,
        hp.date_of_birth,
        hp.hp_country,
        hp.nationality,
        hp.state,
        hp.email,
        hp.work_email,
        hp.start_date,
        hp.created_at,

        p.phone_number,
        p.timezone,

        a.street,
        coalesce(a.state, a.province) as state_province,
        a.city,
        a.zip,
        a.country,
        concat(
            a.street, ', ', a.city, ', ', state_province, ', ', a.zip, ', ', a.country
        ) as full_address,

        null as ethnicity, -- need to refactor, prod has changed
        null as gender, -- need to refactor, prod has changed

        -- Compensation
        c.compensation_currency,
        c.compensation_scale,
        c.compensation_rate,
        c.annualized_compensation_estimated,

        -- Work
        c.is_contract_active as is_worker_active,
        case
            when hp.start_date > current_date or hp.start_date is null then 0
            when c.termination_end_date is null or c.termination_end_date > current_date then datediff(day, hp.start_date, current_date)
            when c.termination_end_date <= current_date then datediff(day, hp.start_date, c.termination_end_date)
        end as tenure_days,
        floor((case
            when hp.start_date > current_date or hp.start_date is null then 0
            when c.termination_end_date is null or c.termination_end_date > current_date then datediff(day, hp.start_date, current_date)
            when c.termination_end_date <= current_date then datediff(day, hp.start_date, c.termination_end_date)
        end) / 30) as tenure_months,
        floor((case
            when hp.start_date > current_date or hp.start_date is null then 0
            when c.termination_end_date is null or c.termination_end_date > current_date then datediff(day, hp.start_date, current_date)
            when c.termination_end_date <= current_date then datediff(day, hp.start_date, c.termination_end_date)
        end) / 365) as tenure_years,

        -- Custom Fields
        hcp.custom_fields

    from hris_profiles as hp
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on hp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hp.address_id = a.address_id
        left join hris_custom_fields as hcp
            on hp.hris_profile_id = hcp.hris_profile_id
    qualify row_number() over (partition by hp.hris_profile_id order by c.is_primary_employment desc nulls last, c.created_at desc) = 1
)

select *
from final
