-- ddd_int_workers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd'],
    )
}}

with direct_managers as (
    select
        hr.child_hris_profile_id as hris_profile_id,
        hr.parent_hris_profile_id as manager_hris_profile_id
    from {{ ref('stg_deel_public__hris_relationships') }} as hr
        left join {{ ref('stg_deel_public__hris_relationship_types') }} as hrt
            on hr.hris_relationship_type_id = hrt.hris_relationship_type_id
    where
        hrt.parent_name = 'Direct Manager'
        and hrt.child_name = 'Direct Report'
        and hr.child_hris_profile_id is not null
        and hr.parent_hris_profile_id is not null
),

hris_profiles as ( -- Get spine of all HRIS profiles
    select
        hp.hris_profile_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.organization_id,
        org.organization_uuid,
        hp.slack_user_id,
        hp.address_id,
        hp.worker_id,
        hp.zavvy_company_user_id,

        hp.first_name as legal_first_name,
        hp.middle_name as legal_middle_name,
        hp.last_name as legal_last_name,
        concat(hp.preferred_first_name, ' ', hp.preferred_last_name) as full_name,
        hp.preferred_first_name,
        hp.preferred_last_name,
        hp.preferred_name,
        dm.manager_hris_profile_id,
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
        hp.hris_profile_id,
        hp.hris_profile_oid,
        hp.user_id,
        hp.organization_id,
        hp.organization_uuid,
        hp.slack_user_id,
        hp.address_id,
        hp.worker_id,
        hp.zavvy_company_user_id,
        he.hris_employment_id,
        he.contract_oid,
        he.team_id,
        he.client_legal_entity_id,
        c.contract_id,
        hp.manager_hris_profile_id,
        hp.manager_worker_id,

        he.job_title,
        he.name as contract_name,
        he.seniority_level,
        he.hiring_status as worker_status,
        he.is_primary,
        he.state as contract_state,
        he.country as contract_country,
        he.start_date as contract_start_date,
        he.completion_date as contract_completed_at,
        he.created_at as contract_created_at,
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
        null as gender -- need to refactor, prod has changed

    from {{ ref('stg_deel_public__hris_employments') }} as he
        inner join hris_profiles as hp
            on he.hris_profile_id = hp.hris_profile_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on he.contract_oid = c.contract_oid
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on hp.address_id = a.address_id
    where he.is_primary = true
)

select *
from final
