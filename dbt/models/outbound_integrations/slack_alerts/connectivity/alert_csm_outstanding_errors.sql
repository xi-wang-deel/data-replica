-- alert_csm_outstanding_errors.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
    enabled = false
) }}

with daily_errors as ( -- Outstanding errors in last 5 day

    select *
    from {{ ref('fact_integration_syncs_daily') }}
    where
        sync_created_at::date >= current_date - 5
        and is_outstanding = true
        and is_resolved = false
        and error_category = 'client preventable error'

),

gp_errors as (  -- Exclude resolved errors for 'gp' segment

    select daily_errors.*
    from daily_errors
        inner join {{ ref('stg_deel_hr__resources') }} as hr
            on daily_errors.resource_id = hr.resource_id
    where
        daily_errors.integration_segment = 'gp'
        and hr.is_error = true

),

accounting_errors as (  -- Exclude resolved errors for 'accounting' segment

    select daily_errors.*
    from daily_errors
        left join
            {{ ref('stg_deel_accounting__resources') }} as ac
            on daily_errors.resource_id = ac.sync_attempt_id
    where
        daily_errors.integration_segment = 'accounting'
        and ac.is_error = true

),

all_errors as (  -- Combine all errors

    select * from gp_errors
    union all
    select * from accounting_errors

),

error_summary as (  -- Aggregate outstanding errors by org

    select
        organization_id,
        iff(
            integration_name = 'xero_v2', 'Xero 2.0', initcap(integration_name)
        ) as integration_name,
        min(sync_created_at::date) as first_day,
        count(*) as count_outstanding_errors
    from all_errors
    group by 1, 2

),

organization_details as (  -- Get organization details

    select
        organization_id,
        name as org_name,
        csm,
        csm_email,
        split_part(csm, ' ', 1) as csm_first_name
    from {{ ref('dim_organization') }}

),

slack_users as (  -- Get Slack user details

    select
        work_email,
        slack_user_id
    from {{ ref('dim_deelers_categorization') }}

),

combined_messages as (  -- Combine messages for each Slack user

    select
        slack_users.slack_user_id,
        organization_details.csm_first_name,
        listagg(
            'Your client ' || organization_details.org_name
            || ' has ' || error_summary.count_outstanding_errors
            || ' unactioned error(s) for their '
            || error_summary.integration_name
            || ' integration since '
            || to_char(error_summary.first_day, 'Mon DD')
            || '.',
            '\n'
        ) as combined_message
    from error_summary
        inner join organization_details
            on error_summary.organization_id = organization_details.organization_id
        inner join slack_users
            on organization_details.csm_email = slack_users.work_email
    group by 1, 2

)

select
    'Hello ' || '<@' || slack_user_id || '>!\n'
    || combined_message
    || '\n\nPlease work with your client POC to action them by following the error resolution steps or ask them to pause sync if an action cannot be taken immediately.'  -- noqa
        as message
from combined_messages
