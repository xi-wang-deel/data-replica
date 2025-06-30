-- alert_accounting_integration_not_activated

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with unactivated_accounting_integrations as (

    select
        integration_id,
        organization_id,
        iff(
            integration_name = 'xero_v2', 'Xero 2.0', initcap(integration_name)
        ) as integration_name,
        integration_connected_at
    from {{ ref('fact_integrations') }}
    where
        integration_category = 'accounting'
        -- integrations that passed 6-week threshold in the last 7 days
        and integration_connected_at between dateadd(week, -6, current_date - 7) and dateadd(week, -6, current_date)
        and integration_deleted_at is null
        and integration_activated_at is null

),

organizations as (

    select
        organization_id,
        name as org_name,
        csm,
        csm_email
    from {{ ref('dim_organization') }}

),

slack_users as (

    select
        work_email,
        slack_user_id
    from {{ ref('dim_deelers_categorization') }}

),

integration_alerts as (

    select distinct
        integrations.organization_id,
        integrations.integration_name,
        organizations.org_name,
        coalesce(slack_users.slack_user_id, 'fallback') as slack_target_id
    from unactivated_accounting_integrations as integrations
        inner join organizations
            on integrations.organization_id = organizations.organization_id
        left join slack_users
            on organizations.csm_email = slack_users.work_email

),

combined_messages as (  -- Combine messages for each Slack user

    select
        slack_target_id,
        listagg(
            '*' || org_name || '* configured their *' || integration_name || '* integration over 6 weeks ago but hasn’t activated it yet.',
            '\n'
        ) as combined_text
    from integration_alerts
    group by 1

)

select
    -- noqa: disable=all
    ':warning: *Pending Accounting Integration Activation*\n\n' ||
    'Hey ' || 
        case 
            when slack_target_id = 'fallback' then '<@U05M68KB188> and <@U08C70ZFSL8>'
            else '<@' || slack_target_id || '>'
        end || ',\n' ||
    combined_text || '\n\n' ||
    'Consider reaching out to help them complete the setup. ' ||
    'Feel free to loop in someone from the <!subteam^S0882R3L9GU> — or <@U05M68KB188>, <@U08C70ZFSL8> — if helpful.'
    as message
from combined_messages
