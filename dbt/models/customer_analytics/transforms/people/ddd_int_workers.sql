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
    from {{ ref('stg_deel_public_stream__hris_relationships') }} as hr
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
        --         hp.zavvy_company_user_id, -- Not in Estuary stream
        hp.external_id,
        hp.slack_user_id,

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
        manager_information.user_id as manager_user_id,

        hp.date_of_birth,
        hp.country as hp_country,
        hp.nationality,
        hp.state,
        hp.email,
        hp.work_email,
        hp.start_date,
        hp.created_at

    from {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
        left join direct_managers as dm
            on hp.hris_profile_id = dm.hris_profile_id
        left join {{ ref('stg_deel_public_stream__hris_profiles') }} as manager_information
            on dm.manager_hris_profile_id = manager_information.hris_profile_id
        left join {{ ref('stg_deel_public_stream__organizations') }} as org
            on hp.organization_id = org.organization_id
),

hris_home_address as ( -- CTE to bring information about Deelers' addresses
    select
        hpa.hris_profile_id,
        a.street,
        coalesce(a.state, a.province) as state_province,
        a.city,
        a.zip,
        a.country,
        concat(
            iff(a.street is not null, concat(a.street, ', '), ''),
            iff(a.city is not null, concat(a.city, ', '), ''),
            iff(state_province is not null, concat(state_province, ', '), ''),
            iff(a.zip is not null, concat(a.zip, ', '), ''),
            iff(a.country is not null, a.country, '')
        ) as full_address

    from {{ ref('stg_deel_public_stream__hris_profile_addresses_live') }} as hpa
        left join {{ ref('stg_deel_public_stream__addresses') }} as a
            on hpa.address_id = a.address_id
    where hpa.type = 'HOME'
),

hris_postal_address as ( -- CTE to bring information about Deelers' addresses
    select
        hpa.hris_profile_id,
        coalesce(a.state, a.province) as state_province,
        concat(
            iff(a.street is not null, concat(a.street, ', '), ''),
            iff(a.city is not null, concat(a.city, ', '), ''),
            iff(state_province is not null, concat(state_province, ', '), ''),
            iff(a.zip is not null, concat(a.zip, ', '), ''),
            iff(a.country is not null, a.country, '')
        ) as full_postal_address

    from {{ ref('stg_deel_public_stream__hris_profile_addresses_live') }} as hpa
        left join {{ ref('stg_deel_public_stream__addresses') }} as a
            on hpa.address_id = a.address_id
    where hpa.type = 'POSTAL'
),

hris_contract_address as ( -- CTE to bring information about Deelers' addresses
    select
        hpa.hris_profile_id,
        coalesce(a.state, a.province) as state_province,
        concat(
            iff(a.street is not null, concat(a.street, ', '), ''),
            iff(a.city is not null, concat(a.city, ', '), ''),
            iff(state_province is not null, concat(state_province, ', '), ''),
            iff(a.zip is not null, concat(a.zip, ', '), ''),
            iff(a.country is not null, a.country, '')
        ) as full_contract_address

    from {{ ref('stg_deel_public_stream__hris_profile_addresses_live') }} as hpa
        left join {{ ref('stg_deel_public_stream__addresses') }} as a
            on hpa.address_id = a.address_id
    where hpa.type = 'CONTRACT'
    qualify row_number() over (partition by hpa.hris_profile_id order by hpa.created_at desc) = 1
),

eeo_base as ( -- CTE to be used as a base for EEO data
    select
        pd.hris_profile_demographic_id,
        pd.hris_profile_id,
        pdo.demographic_option_type,
        pdo.name
    from {{ ref('stg_deel_public_stream__new_hris_profile_demographics_live') }} as pd
        left join {{ ref('stg_deel_public_stream__hris_profile_demographic_options_live') }} as pdo
            on pd.hris_profile_demographic_option_id = pdo.hris_profile_demographic_option_id
),

eeo as ( -- CTE to bring all information about EEO
    select
        hris_profile_id,
        max(case when demographic_option_type = 'GENDER' then name end) as gender,
        max(case when demographic_option_type = 'ETHNICITY' then name end) as ethnicity,
        max(case when demographic_option_type = 'PRONOUNS' then name end) as pronouns,
        max(case when demographic_option_type = 'DISABILITY_STATUS' then name end) as disability_status,
        max(case when demographic_option_type = 'NEURODIVERSITY' then name end) as neurodiversity,
        max(case when demographic_option_type = 'RELIGIOUS_BELIEFS' then name end) as religious_beliefs,
        max(case when demographic_option_type = 'VETERAN_STATUS' then name end) as veteran_status,
        max(case when demographic_option_type = 'SEXUAL_ORIENTATION' then name end) as sexual_orientation

    from eeo_base
    group by all
),

nationalities as ( -- CTE to bring information about Deelers' nationalities
    select
        hris_profile_id,
        code,
        created_at
    from {{ ref('stg_deel_public_stream__hris_profile_nationalities_live') }}

    qualify row_number() over (partition by hris_profile_id order by created_at desc) = 1 -- gets the most recent nationality entry
),

work_location as (
    select
        hpl.hris_profile_id,
        hl.name as work_location
    from {{ ref('stg_deel_public_stream__hris_profile_labels_live') }} as hpl
        left join {{ ref('stg_deel_public__hris_labels') }} as hl
            on hpl.hris_label_id = hl.hris_label_id
        left join {{ ref('stg_deel_public_stream__hris_label_groups_live') }} as hlg
            on
                hl.hris_label_group_id = hlg.hris_label_group_id
                and hlg.name = 'Work Location'
),

worker_department as (
    select
        hpos.hris_profile_id,
        ht.hris_team_name as department
    from {{ ref('stg_deel_public_stream__hris_org_structures_live') }} as hos
        inner join {{ ref('stg_deel_public_stream__hris_teams_live') }} as ht
            on
                hos.hris_org_structure_id = ht.hris_org_structure_id
        inner join {{ ref('stg_deel_public_stream__hris_positions_live') }} as hpos
            on
                ht.hris_team_id = hpos.hris_team_id
                and hpos.is_supportive = false
    where hos.org_structure_type = 'DEPARTMENT'
),

org_structures as (
    select
        hris_profile_id,
        array_agg(
            object_construct(
                'id', hris_org_structure_id,
                'name', org_structure_name,
                'positions', positions
            )
        ) as org_structures
    from (
        select
            hpos.hris_profile_id,
            hstruct.hris_org_structure_id,
            hstruct.org_structure_name,
            array_agg(
                object_construct(
                    'team', hteam.hris_team_name,
                    'teamId', hteam.hris_team_id,
                    'role', hr.role_name,
                    'roleId', hr.role_uuid,
                    'supportive', hpos.is_supportive
                )
            ) as positions
        from {{ ref('stg_deel_public_stream__hris_positions_live') }} as hpos
            inner join {{ ref('stg_deel_public_stream__hris_teams_live') }} as hteam
                on hpos.hris_team_id = hteam.hris_team_id
            inner join {{ ref('stg_deel_public_stream__hris_org_structures_live') }} as hstruct
                on hteam.hris_org_structure_id = hstruct.hris_org_structure_id
            left join {{ ref('stg_deel_public_stream__roles_live') }} as hr
                on hpos.role_id = hr.role_uuid
        where hpos.is_supportive = false
        group by all
    )
    group by all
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
        --         hp.zavvy_company_user_id, -- Not in Estuary stream
        hp.external_id,
        hp.slack_user_id,
        c.hris_employment_id,
        c.contract_oid,
        c.group_id,
        hp.manager_user_id,
        c.client_legal_entity_id,
        c.contract_id,
        c.employee_number,
        case
            when c.employee_type in ('EMPLOYEE_FT') then 'Full Time'
            when c.employee_type in ('EMPLOYEE_PT') then 'Part Time'
            when c.employee_type in ('ON_LEAVE') then 'On Leave'
            when c.employee_type in ('TERMINATED') then 'Terminated'
            else c.employee_type::text
        end as employee_type,
        hp.manager_hris_profile_oid as manager_deel_people_id,
        hp.manager_worker_id,
        p.profile_id,

        c.job_title,
        c.contract_name,
        c.seniority_level as seniority,
        c.worker_status,
        c.contract_state,
        c.contract_country_code,
        c.first_work_date as contract_start_date,
        c.termination_end_date,
        c.end_date,
        c.created_at as contract_created_at,
        c.contract_type,
        c.contract_type_main,
        c.status as contract_status,
        c.pdf as contract_url,
        c.description as contract_scope,
        c.payroll_department,
        c.payroll_division,

        -- HRIS Profile Details
        hp.legal_first_name,
        hp.legal_middle_name,
        hp.legal_last_name,
        hp.full_name as preferred_full_name,
        hp.preferred_first_name,
        hp.preferred_last_name,
        hp.preferred_name,
        hp.manager_first_name,
        hp.manager_last_name,
        hp.manager_preferred_name,
        hp.manager_work_email,
        hp.date_of_birth,
        hp.hp_country,
        n.code as nationality_country_code,
        country.name as nationality_country_name,
        hp.state,
        hp.email,
        hp.work_email,
        hp.start_date,
        hp.created_at,
        wl.work_location,
        wd.department,

        p.phone_number,
        p.timezone,

        pha.full_postal_address,
        cha.full_contract_address,
        ha.full_address,
        ha.zip as zip_code,
        ha.street,
        ha.state_province,
        ha.city,
        ha.country,

        eeo.gender,
        eeo.ethnicity,
        eeo.pronouns,
        eeo.disability_status,
        eeo.neurodiversity,
        eeo.religious_beliefs,
        eeo.veteran_status,
        eeo.sexual_orientation,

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
        hcp.custom_fields,
        os.org_structures

    from hris_profiles as hp
        left join {{ ref('ddd_int_worker_contracts') }} as c
            on hp.hris_profile_id = c.hris_profile_id
        left join {{ ref('stg_deel_public_stream__profile') }} as p
            on c.contractor_profile_id = p.profile_id
        left join {{ ref('stg_deel_public_stream__addresses') }} as a
            on hp.address_id = a.address_id
        left join hris_home_address as ha
            on hp.hris_profile_id = ha.hris_profile_id
        left join hris_postal_address as pha
            on hp.hris_profile_id = pha.hris_profile_id
        left join hris_contract_address as cha
            on hp.hris_profile_id = cha.hris_profile_id
        left join eeo
            on hp.hris_profile_id = eeo.hris_profile_id
        left join nationalities as n
            on hp.hris_profile_id = n.hris_profile_id
        left join hris_custom_fields as hcp
            on hp.hris_profile_id = hcp.hris_profile_id
        left join work_location as wl
            on hp.hris_profile_id = wl.hris_profile_id
        left join worker_department as wd
            on hp.hris_profile_oid = wd.hris_profile_id
        left join {{ ref('stg_seeds_countries') }} as country
            on n.code = country.alpha_2
        left join org_structures as os
            on hp.hris_profile_oid = os.hris_profile_id
    qualify row_number() over (partition by hp.hris_profile_id order by c.is_primary_employment desc nulls last, c.created_at desc) = 1
)

select *
from final
