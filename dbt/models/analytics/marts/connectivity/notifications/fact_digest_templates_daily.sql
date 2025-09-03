-- fact_digest_templates_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'notifications',
    tags = ['daily']
) }}

with per_email_template as ( -- notifications per email × template

    select
        email_created_at::date as digest_date,
        email_id,
        template_name,
        sum(notification_count) as notifications_in_email_template
    from {{ ref('int_digest_email_template_events') }}
    group by 1, 2, 3

),


per_email as ( -- totals per email
    select
        digest_date,
        email_id,
        sum(notifications_in_email_template) as batch_total_notifications
    from per_email_template
    group by 1, 2

),

per_email_attr as ( -- per-email proportional attribution, then we’ll roll up to day × template

    select
        per_email_template.digest_date,
        per_email_template.email_id,
        per_email_template.template_name,
        per_email_template.notifications_in_email_template,
        per_email.batch_total_notifications,
        greatest(per_email.batch_total_notifications - 1, 0) as saved_emails_this_email,
        per_email_template.notifications_in_email_template / nullif(per_email.batch_total_notifications, 0) as share_within_email,
        greatest(per_email.batch_total_notifications - 1, 0)
        * (per_email_template.notifications_in_email_template / nullif(per_email.batch_total_notifications, 0)) as emails_saved_attr_this_email
    from per_email_template
        inner join per_email on per_email_template.digest_date = per_email.digest_date and per_email_template.email_id = per_email.email_id

),

digest_day_totals as ( -- digest-eligible daily totals (global per day)

    select
        digest_date,
        sum(batch_total_notifications) as daily_total_counterfactual_emails,
        count(distinct email_id) as daily_total_digest_emails_sent,
        sum(batch_total_notifications) - count(distinct email_id) as daily_total_emails_saved
    from per_email
    group by 1

),

non_digest_daily as ( -- daily non-digest emails actually sent (excludes digest + mandatory)

    select
        email_sent_at::date as digest_date,
        count(*) as daily_total_non_digest_emails_sent
    from {{ ref('int_emails') }}
    where
        has_sent = true
        and email_source = 'aws'
        and is_mandatory = false
        and email_template_name not in ('DAILY_DIGEST', 'DIGEST')
        and email_sent_at::date >= '2025-08-20'
    group by 1

),

day_template as ( -- roll up per-email attribution to day × template

    select
        digest_date,
        template_name,
        sum(notifications_in_email_template) as digested_notifications,
        sum(emails_saved_attr_this_email) as emails_saved_attributed
    from per_email_attr
    group by 1, 2

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['day_template.digest_date', 'day_template.template_name']) }} as unique_key,
        day_template.digest_date as reporting_date,
        day_template.template_name,

        -- template-grain metrics
        day_template.digested_notifications,
        day_template.emails_saved_attributed,

        -- digest-eligible daily totals (repeat per row; use max() in BI)
        digest_day_totals.daily_total_counterfactual_emails as daily_total_counterfactual_emails_digest,
        digest_day_totals.daily_total_digest_emails_sent as daily_total_digest_emails_sent,
        digest_day_totals.daily_total_emails_saved as daily_total_emails_saved,

        -- overall totals (digest + non-digest)
        coalesce(non_digest_daily.daily_total_non_digest_emails_sent, 0) as overall_total_non_digest_emails_sent,
        coalesce(non_digest_daily.daily_total_non_digest_emails_sent, 0)
        + digest_day_totals.daily_total_counterfactual_emails as overall_total_counterfactual_emails,
        coalesce(non_digest_daily.daily_total_non_digest_emails_sent, 0)
        + digest_day_totals.daily_total_digest_emails_sent as overall_total_actual_emails

    from day_template
        inner join digest_day_totals
            on day_template.digest_date = digest_day_totals.digest_date
        left join non_digest_daily
            on day_template.digest_date = non_digest_daily.digest_date

)

select *
from final
