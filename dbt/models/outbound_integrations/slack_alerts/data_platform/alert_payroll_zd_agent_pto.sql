-- alert_payroll_zd_agent_pto.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}



with zd_payroll_groups as (
    select group_id
    from {{ ref('stg_zendesk_support_deel__groups') }}
    where group_category = 'Payroll' and group_status = 'active'
),

zd_user_subset as (
    select gm.user_id
    from {{ ref('stg_zendesk_support_deel__groups_members') }} as gm
        inner join zd_payroll_groups as g on gm.group_id = g.group_id
),

deel_employees as (
    select
        e.deel_profile_id,
        e.zendesk_user_id,
        e.deel_work_email,
        e.name,
        e.job_title,
        e.department,
        e.manager_deel_work_email,
        e.manager_name
    from {{ ref('int_deel_employees') }} as e
        inner join zd_user_subset as zd on e.zendesk_user_id = zd.user_id
    where e.zendesk_user_id is not null
),

pto_logs as (
    select
        pto.profile_id,
        pto.pto_date,
        pto.hours,
        pto.local_timezone,
        de.*
    from {{ ref('int_deel_engage_pto_pto_logs') }} as pto
        inner join deel_employees as de on pto.employee_deel_email = de.deel_work_email
    where
        pto.pto_date >= current_date - 7 -- PTO in the past seven days
        and pto.pto_date <= current_date -- and PTO today
)

select *
from pto_logs
