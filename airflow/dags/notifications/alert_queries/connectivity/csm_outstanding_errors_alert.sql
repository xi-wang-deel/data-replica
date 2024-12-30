-- csm_outstanding_errors_alert.sql

with error_summary as (  -- Aggregate outstanding errors for the 4-day window

    select
        organization_id,
        iff(
            integration_name = 'xero_v2', 'Xero 2.0', initcap(integration_name)
        ) as integration_name,
        min(sync_created_at::date) as first_day,
        count_if(is_outstanding = true) as count_outstanding_errors
    from analytics.connectivity.fact_integration_syncs_daily
    where
        sync_created_at::date >= current_date - 5
        and sync_created_at::date <= current_date - 2  -- exclude yesterday
        and is_outstanding = true
        and is_resolved = false
    group by 1, 2

),

organization_details as ( -- Get organization details

    select
        organization_id,
        name as org_name,
        account_owner,
        account_owner_email,
        split_part(account_owner, ' ', 1) as csm_first_name
    from analytics.core.dim_organization

),

slack_users as ( -- Get Slack user details

    select
        work_email,
        slack_user_id
    from analytics.data_internal.dim_deelers_categorization

),

combined_messages as ( -- Combine messages for each Slack user

    select
        slack_users.slack_user_id,
        organization_details.csm_first_name,
        listagg(
            'Your client, ' || organization_details.org_name
            || ', has ' || error_summary.count_outstanding_errors
            || ' unactioned errors for their ' || error_summary.integration_name
            || ' integration from '
            || to_char(error_summary.first_day, 'Mon DD')
            || '.',
            '\n'
        ) as combined_message
    from error_summary
    inner join organization_details
        on error_summary.organization_id = organization_details.organization_id
    left join slack_users
        on organization_details.account_owner_email = slack_users.work_email
    where error_summary.count_outstanding_errors > 0
    group by 1, 2

)

select
    'Hello ' || csm_first_name || '! <@' || slack_user_id || '>\n'
    || combined_message
    || '\n\nPlease work with your point of contact to action them by following the error resolution steps or ask them to pause sync if an action cannot be taken immediately. [How to pause/unpause an employee?](https://www.loom.com/share/921ef7752265412094d70a29edca7a17)'
        as message
from combined_messages
