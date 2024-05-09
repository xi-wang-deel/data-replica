-- dim_deel_employees.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with employee_spine as (
    select *
    from {{ ref('int_deel_employees') }}
    where
        end_date is null
        or end_date > current_date
),

latest_ic_work_statement_info as (
    select
        contract_id,
        rate,
        cycle_scale,
        currency,
        effective_date,
        status,
        amended_fields
    from {{ ref('int_work_statements') }}
    -- getting the latest salary for each contract
    qualify row_number() over (partition by contract_id order by created_at desc) = 1
),

active_contractors as (
    select
        null as employee_id,
        null as employment_id,
        ic.worker_profile_id as profile_id,
        ic.hris_profile_id,
        null as employee_number,
        ic.contract_id,
        ic.contract_oid,
        ic.organization_id,

        e.first_name,
        e.last_name,
        null as preferred_name,
        e.birth_date,
        e.email,
        ic.contract_type_main,

        e.street,
        e.city,
        e.residential_province as state,
        coalesce(e.country, e.citizen_country) as country,
        e.zip,

        ic.job_title_name as job_title,
        null as deel_payroll_start_date,
        ic.start_date,
        ws.status,
        ic.payment_cycle_scale as scale,
        'contractor' as type,
        'null' as pay_type,
        ic.compensation_currency as pay_currency,
        ic.compensation_rate as rate,
        ic.employment_term_effective_date as effective_date,
        ws.amended_fields as amended_items
    from {{ ref('int_contracts') }} as ic
        left join latest_ic_work_statement_info as ws
            on ic.contract_id = ws.contract_id
        left join {{ ref('int_profile') }} as e
            on ic.worker_profile_id = e.profile_id
        left join {{ ref('int_deel_hr__hris_profiles') }} as hp
            on
                ic.hris_profile_id = hp.hris_profile_id
                and ic.organization_id = hp.organization_id
    where
        ic.contract_type_main = 'ic'
        --and ic.worker_profile_type = 'contractor'
        and ws.status = 'active'
        and hp.is_hris_profile_active = true -- selecting only records only where the matching hris profile is active
        and ic.is_active_now = true
),

active_employments as (
    select
        e.employee_id, -- employment schema pk
        emp.employment_id,
        e.profile_id, -- Deel profile id - public.profile
        c.hris_profile_id, -- Deel HRIS profile ID
        emp.employee_number, -- worker number in ssot
        c.contract_id, -- Contract ID from contract table
        emp.contract_oid, -- contract_oid from the Employment record
        c.organization_id,

        e.first_name, -- legal first name in ssot
        e.last_name, -- legal last name in ssot
        e.preferred_name, -- null for some
        e.birth_date, -- dob in ssot
        emp.email, -- work email in ssot
        c.contract_type_main,

        -- Address Information
        a.street,
        a.city,
        a.state,
        a.country,
        a.zip,

        -- Payroll Info from Employment Terms field
        -- note we are selecting the Active Employment Term for this Employment_id
        et.job_title,
        emp.deel_payroll_start_date,
--         et.start_date,
        c.start_date,
        et.status,
        c.compensation_scale as scale,
--         et.scale,
        et.type,
        et.pay_type,
        c.compensation_currency as pay_currency,
--         et.pay_currency,
        c.compensation_rate as rate
--         et.rate,
        et.effective_date,
        et.amended_items
    from
        {{ ref('stg_deel_employment__employees') }} as e
        left join {{ ref('stg_deel_employment__employments') }} as emp
            on e.employee_id = emp.employee_id
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on emp.employment_id = et.employment_id
        left join {{ ref('stg_deel_public__addresses') }} as a
            on e.address_id = a.address_id
        left join {{ ref('int_contracts') }} as c
            on emp.contract_oid = c.contract_oid
        left join {{ ref('int_deel_hr__hris_profiles') }} as hp
            on
                c.hris_profile_id = hp.hris_profile_id
                and c.organization_id = hp.organization_id
    where
        et.status = 'ACTIVE' -- filtering only to matches where the Employment Terms are active
        and c.is_active_now = true
        and hp.is_hris_profile_active = true -- selecting only records only where the matching hris profile is active
        and et.type != 'TERMINATED'
),

combine_types as (
    select *
    from active_contractors

    union all

    select *
    from active_employments
),

final as (
    select
        -- Primary Key
        es.engage_org_profile_id,

        -- Foreign Keys
        es.manager_engage_org_profile_id,
        es.deel_profile_id,
        es.jira_user_id,
        es.salesforce_user_id,
        es.zendesk_user_id,
        es.hris_profile_id,

        ae.employee_number, -- worker number in ssot
        ae.contract_id, -- Contract ID from contract table
        ae.contract_oid, -- contract_oid from the Employment record

        -- Org Chart Dimensions
        es.deel_work_email,
        es.name,
        es.job_title,
        es.department,
        es.manager_deel_work_email,
        es.manager_name,
        es.manager_job_title,
        es.manager_department,
        es.work_relationship,

        es.start_date,
        es.end_date,
        ae.contract_type_main,

        ae.first_name, -- legal first name in ssot
        ae.last_name, -- legal last name in ssot
        ae.preferred_name, -- null for some
        ae.birth_date, -- dob in ssot
        ae.email, -- work email in ssot
        -- invite email, where do they get this?

        -- Address Information
        ae.street,
        ae.city,
        ae.state,
        ae.country,
        ae.zip,

        -- Payroll Info from Employment Terms field
        -- note we are selecting the Active Employment Term for this Employment_id
        ae.deel_payroll_start_date,
        ae.start_date as terms_start_date,
        ae.status,
        ae.scale,
        ae.type,
        ae.pay_type,
        ae.pay_currency,
        ae.rate,
        ae.effective_date,
        ae.amended_items
    from employee_spine as es
        left join combine_types as ae
            on es.hris_profile_id = ae.hris_profile_id
)

select *
from final
