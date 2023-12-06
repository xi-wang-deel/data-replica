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
    from {{ ref('int_deel_engage_deel_org_chart') }}
),

salesforce_users_today as ( -- selects salesforce user partition from today
    select
        user_id,
        email
    from {{ ref('int_salesforce_users_daily') }}
    where
        partition_date = max_partition_date
        and is_currently_active = true
),

last_deel_profile as ( -- selects 1 deel profile record per email
    select
        profile_id,
        email
    from {{ ref('stg_deel_public__profile') }}
    where email ilike any ('%@deel.com', '%@letsdeel.com')
    qualify row_number() over (partition by email order by last_login desc) = 1
    -- this qualify selects 1 profile per email, selecting the record with the most recent last_login timestamp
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
        gu.user_id as gainsight_user_id,

        -- Org Chart Dimensions
        org.deel_work_email,
        org.name,
        org.job_title,
        org.department,
        org.manager_deel_work_email,
        org.manager_name,
        org.manager_job_title,
        org.manager_department,
        org.work_relationship,

        -- Date of most recent org chart snapshot
        org.inserted_date

    from org_chart_today as org
        left join last_deel_profile as p
            on org.deel_work_email = p.email
        left join {{ ref('stg_jira_deel__user') }} as ju
            on org.deel_work_email = ju.email
        left join salesforce_users_today as su
            on org.deel_work_email = su.email
        left join {{ ref('int_zendesk_support_deel__users') }} as zu
            on org.deel_work_email = zu.email
        left join {{ ref('stg_gainsight_deel__user') }} as gu
            on org.deel_work_email = gu.email
)

select *
from final
