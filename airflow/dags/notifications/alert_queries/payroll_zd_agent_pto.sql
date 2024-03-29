

with zd_payroll_groups as (
    select group_id
    from transformation.zendesk_support.stg_zendesk_support_deel__groups
    where group_category = 'Payroll' and group_status = 'active'
),

zd_user_subset as (
    select user_id
    from transformation.zendesk_support.stg_zendesk_support_deel__groups_members as gm
        inner join zd_payroll_groups as g on gm.group_id = g.group_id
),

deel_employees as (
    select
        deel_profile_id,
        zendesk_user_id,
        deel_work_email,
        name,
        job_title,
        department,
        manager_deel_work_email,
        manager_name
    from transformation.dbt_core.int_deel_employees as e
        inner join zd_user_subset as zd on zd.user_id = e.zendesk_user_id
    where zendesk_user_id is not null
),

pto_logs as (
    select
        pto.profile_id,
        pto.pto_date,
        pto.hours,
        pto.local_timezone,
        de.*
    from transformation.dbt_deel_pto.int_deel_engage_pto_pto_logs as pto
        inner join deel_employees as de on de.deel_work_email = pto.employee_deel_email
    where
        pto.pto_date >= current_date -7 -- PTO in the past seven days
        and pto.pto_date <= current_date -- and PTO today
)

select *
from pto_logs
