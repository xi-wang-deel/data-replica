-- alert_email_template_spam_cooldown

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with bounds as ( -- Date bounds for rolling 7 days

    select
        dateadd(day, -7, current_date) as start_day,
        dateadd(day, -1, current_date) as end_day

),

fact_emails as ( -- Base email data filtered for non-test, enabled templates

    select
        emails.email_sent_at::date as sent_date,
        emails.email_template_name,
        emails.email_template_owner_team,
        lower(trim(emails.email_address)) as recipient_key
    from {{ ref('fact_emails') }} as emails
        left join {{ ref('templates_exclusion_from_alerts') }} as exclusions
            on emails.email_template_name = exclusions.template_name
    where
        emails.is_test_email = false
        and emails.is_template_disabled = false
        and emails.has_sent = true
        and emails.email_source = 'aws'
        and {{ exclude_internal_emails('emails.email_address') }}
        and exclusions.template_name is null  -- exclude irrelevant templates

),

dim_templates as ( -- Template metadata with owner team information

    select distinct
        templates.template_name as email_template_name,
        templates.owner_team,
        templates.owner_slack_group_id,
        templates.owner_slack_team,
        templates.template_description,
        templates.audiences as audience
    from {{ ref('dim_notification_templates') }} as templates
        left join {{ ref('templates_exclusion_from_alerts') }} as exclusions
            on templates.template_name = exclusions.template_name
    where
        templates.is_mandatory = false -- exclude mandatory templates
        and exclusions.template_name is null  -- exclude irrelevant templates

),

daily_counts as ( -- Daily per-user sends per template

    select
        fact_emails.sent_date as alert_date,
        fact_emails.email_template_name,
        coalesce(nullif(fact_emails.email_template_owner_team, ''), dim_templates.owner_team) as owner_team,
        dim_templates.owner_slack_group_id,
        dim_templates.owner_slack_team,
        dim_templates.audience,
        dim_templates.template_description,
        fact_emails.recipient_key,
        count(*) as sends_per_user
    from fact_emails
        inner join bounds
            on
                fact_emails.sent_date >= bounds.start_day
                and fact_emails.sent_date <= bounds.end_day
        left join dim_templates on fact_emails.email_template_name = dim_templates.email_template_name
    group by all

),

templates_over_threshold as ( -- Templates exceeding default per-user/day threshold

    select
        alert_date,
        email_template_name,
        owner_team,
        owner_slack_group_id,
        owner_slack_team,
        audience,
        template_description,
        count(distinct recipient_key) as affected_users
    from daily_counts
    where sends_per_user > 5 -- default per-user/day threshold
    group by all

),

-- ===== 2) Cooldown (strict 6-day) =====
base as (  -- yesterday’s candidates

    select
        alert_date,
        email_template_name,
        owner_team,
        owner_slack_group_id,
        owner_slack_team,
        audience,
        template_description,
        affected_users
    from templates_over_threshold
    where alert_date = dateadd(day, -1, current_date)

),

recent as (  -- any alert for same template in prior 6 days

    select
        email_template_name,
        max(alert_date) as last_alert_date
    from templates_over_threshold
    where alert_date between dateadd(day, -7, current_date) and dateadd(day, -2, current_date)
    group by 1

),

eligible as (  -- strict cooldown: suppress if any prior exists in window
    select
        base.alert_date,
        base.email_template_name,
        base.owner_team,
        base.owner_slack_group_id,
        base.owner_slack_team,
        case
            when base.owner_slack_group_id is not null
                then '<!subteam^' || base.owner_slack_group_id || '|@' || regexp_replace(base.owner_slack_team, '^@', '') || '>'
            when base.owner_slack_team is not null
                then '@' || regexp_replace(base.owner_slack_team, '^@', '')
            else coalesce(base.owner_team, 'unknown')
        end as owner,
        base.audience,
        base.template_description,
        base.affected_users,
        case
            when base.affected_users >= 50 then '🔴'
            when base.affected_users >= 10 then '🟠'
            else '🟡'
        end as severity_emoji
    from base
        left join recent  -- noqa
            on base.email_template_name = recent.email_template_name
    where recent.email_template_name is null

)
-- noqa: disable=all
select
    severity_emoji || ' High send volume alert (>5 emails to the same email recipient in one day)' || char(10) ||
    'Template: ' || email_template_name || char(10) ||
    iff(eligible.template_description is not null
        and eligible.template_description != 'todo',
    'Description: ' || template_description || char(10),
    '') ||
    'Owner: ' || owner || char(10) ||
    'Audience: ' || coalesce(to_varchar(audience), 'unknown') || char(10) ||
    'Affected email recipients: ' || eligible.affected_users || char(10) ||
    'Full recipient list attached as CSV.' as message
from eligible
order by affected_users desc, email_template_name
