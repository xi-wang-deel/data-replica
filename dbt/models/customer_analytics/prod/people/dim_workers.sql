-- dim_workers.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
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
),

hris_employees as ( -- Get all HRIS employments for Deel HRIS Profiles + add additional attributes
    select
        he.hris_employment_id,
        he.hris_profile_id,
        he.contract_oid,
        he.team_id,
        he.client_legal_entity_id,
        c.contract_id,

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

        hp.* exclude hris_profile_id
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
),

last_hris_compensation as ( -- Get the Main HRIS compensation record for each Deel HRIS Employment
    select
        hc.hris_compensation_id,
        hc.hris_employment_id,
        hc.rate,
        hc.scale,
        hc.currency,
        hc.compensation_type,
        hc.created_at
    from {{ ref('stg_deel_public__hris_compensations') }} as hc
    where hc.compensation_type = 'MAIN'
),

hris_terminations as (
    select
        contract_id,
        termination_end_date
    from {{ ref('ddd_int_terminations') }}
),

direct_report_count as ( -- Counts the number of direct reports per Manager
    select
        he.manager_hris_profile_id,
        count(distinct he.hris_profile_id) as count_direct_reports
    from hris_employees as he
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
    where
        he.manager_worker_id is not null
        and he.start_date < current_date
        and (
            coalesce(ht.termination_end_date, he.contract_completed_at) is null
            or coalesce(ht.termination_end_date, he.contract_completed_at) > current_date
        )
        and he.is_primary = true
    group by all
),

final as (
    select
        -- IDs
        he.hris_profile_id,
        he.worker_id,
        he.hris_employment_id,
        he.client_legal_entity_id,
        he.team_id,
        he.contract_oid,
        he.contract_id,
        he.slack_user_id,

        -- Identity Fields
        he.preferred_first_name,
        he.preferred_last_name,
        he.full_name,
        he.legal_first_name,
        he.legal_last_name,
        he.work_email,
        he.date_of_birth,
        he.nationality,

        -- Contact Details
        he.phone_number,
        he.email as personal_email,

        -- Location Fields
        he.full_address,
        he.street,
        he.state_province,
        he.city,
        he.country as residence_country_code,
        he.contract_country as contract_country_code,

        -- Demographics
        he.ethnicity,
        he.gender,

        -- Contract
        he.contract_type_main,
        he.contract_created_at,
        he.start_date,
        he.contract_start_date,
        he.contract_completed_at,
        he.worker_status,
        he.contract_status,
        he.contract_url,
        he.contract_scope,

        -- Compensation
        lhc.currency as compensation_currency,
        lhc.scale as compensation_period,
        lhc.rate as compensation_rate,
        case
            when lhc.scale = 'annual' then lhc.rate
            when lhc.scale = 'monthly' then lhc.rate * 12
            when lhc.scale = 'semimonthly' then lhc.rate * 24
        end as base_annual_compensation,

        -- Org Chart
        he.manager_preferred_name,
        he.manager_first_name,
        he.manager_last_name,
        he.manager_work_email,
        he.manager_worker_id,
        drc.count_direct_reports,

        -- Work
        coalesce(
            he.start_date < current_date
            and (
                coalesce(ht.termination_end_date, he.contract_completed_at) is null
                or coalesce(ht.termination_end_date, he.contract_completed_at) >= current_date
            ), false
        ) as is_worker_active,
        he.seniority_level,
        he.job_title,
        coalesce(drc.count_direct_reports >= 1, false) as is_manager,
        case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end as tenure_days,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 30) as tenure_months,
        floor((case
            when he.start_date > current_date or he.start_date is null then 0
            when ht.termination_end_date is null or ht.termination_end_date > current_date then datediff(day, he.start_date, current_date)
            when ht.termination_end_date <= current_date then datediff(day, he.start_date, ht.termination_end_date)
        end) / 365) as tenure_years,

        -- Hire

        -- Payslips

        -- Termination
        -- Putting termination information in a dim_terminations table instead

        -- Work Location
        he.timezone

    from hris_employees as he
        left join last_hris_compensation as lhc
            on he.hris_employment_id = lhc.hris_employment_id
        left join hris_terminations as ht
            on he.contract_id = ht.contract_id
        left join direct_report_count as drc
            on he.hris_profile_id = drc.manager_hris_profile_id
    where he.is_primary = true
)

select *
from final
