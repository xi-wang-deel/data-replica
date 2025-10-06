-- int_deel_employees.sql

{{
    config(
        materialized = 'table',
        schema = 'core',
        tags = ['daily', 'core']
    )
}}

with org_chart_today as (
    select *
    from {{ ref('int_deel_hr_deel_org_chart') }}
    where is_slack_user_deactivated = false
),

salesforce_users_today as (
    select
        user_id,
        email
    from {{ ref('stg_salesforce_deel__users') }}
    where
        is_currently_active = true
        and user_id not in ('005Vw000000kPcvIAE', '0054P00000CmFDtQAN', '0056Q000008Spd3QAC')
    qualify row_number() over (partition by email order by user_created_at asc) = 1 -- currently we have users with matching emails
),

last_deel_profile as ( -- selects 1 deel profile record per email
    select
        profile_id,
        email,
        user_id
    from {{ ref('stg_deel_public__profile') }}
    where email ilike any ('%@deel.com', '%@letsdeel.com')
    qualify row_number() over (partition by email order by last_login desc) = 1
    -- this qualify selects 1 profile per email, selecting the record with the most recent last_login timestamp
),

profile_contract as ( -- selects 1 contract per work_email
    select
        hris_profile.hris_profile_id,
        hris_profile.work_email,
        hris_profile.start_date,
        to_date(contracts.completion_date) as end_date
    from {{ ref('stg_deel_public__contract') }} as contracts
        left join {{ ref('int_hris_profiles') }} as hris_profile
            on contracts.hris_profile_id = hris_profile.hris_profile_id
    qualify row_number() over (partition by hris_profile.work_email order by contracts.created_at desc) = 1
    -- this qualify selects 1 contract per deel work_email, selecting the record with newest created_at timestamp
),

final as ( -- joins together all tables with Deel Org chart as the spine
    select
        -- Primary Key
        org.engage_org_profile_id,

        -- Foreign Keys
        org.manager_engage_org_profile_id,
        p.profile_id as deel_profile_id,
        ju.id as jira_user_id,
        su.user_id as salesforce_user_id,
        zu.user_id as zendesk_user_id,
        pc.hris_profile_id,
        p.user_id as deel_user_id,
        sl.slack_user_id,

        -- Org Chart Dimensions
        org.deel_work_email,
        org.name,
        org.job_title,
        org.department,
        replace(split(org.department, ' - ')[1], '"', '') as team,
        org.manager_deel_work_email,
        org.manager_name,
        org.manager_job_title,
        org.manager_department,
        org.work_relationship,

        -- contract dimensions
        pc.start_date,
        pc.end_date,

        -- custom dimension
        (
            org.department in ('COGS - Payroll', 'COGS - Global Payroll')
            and org.job_title in (
                'Associate Director, Payroll Operations',
                'Graduate Payroll Associate',
                'Lead Country Manager',
                'Lead Country Manager, Operations',
                'Manager, Payroll',
                'Manager, Payroll Operations',
                'Payroll Admin',
                'Payroll Associate',
                'Payroll Expert',
                'Payroll Specialist',
                'Payroll Manager',
                'Payroll Manager, US',
                'Payroll Senior Associate',
                'Regional Manager, Payroll Operations',
                'Senior Payroll Associate',
                'Senior Payroll Expert',
                'Team Lead, Payroll Operations',
                'Senior Payroll Executive',
                'Senior Executive, Payroll Services',
                'Senior Regional Operation Manager',
                'Team Leader - Payroll Services'
            )
        ) as is_prm

    from org_chart_today as org
        left join last_deel_profile as p
            on org.deel_work_email = p.email
        left join {{ ref('stg_jira_deel__user') }} as ju
            on org.deel_work_email = ju.email
        left join salesforce_users_today as su
            on org.deel_work_email = su.email
        left join {{ ref('int_zendesk_support_deel__users') }} as zu
            on org.deel_work_email = zu.email
        left join profile_contract as pc
            on org.deel_work_email = pc.work_email
        left join {{ ref('stg_slack_deel__users') }} as sl
            on org.deel_work_email = sl.profile_email
)

select *
from final
