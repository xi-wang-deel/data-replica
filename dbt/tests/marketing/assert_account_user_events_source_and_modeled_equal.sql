{{ config(
    severity = 'warn',
    tags = ['salesforce']
) }}

-- We need to know when incremental model is starting to draft from the source and not updating as expected
with base as (
    select
        'int_hubspot_webinar_events' as source,
        count(*) as num_rows
    from {{ ref('int_hubspot_webinar_events') }} as e
        inner join {{ ref('int_account_users') }} as u
            on u.hubspot_id = e.hubspot_id
    where event_action is not null
        and e.event_action != 'event_registered'
        and e.event_at::date = current_date()
        and u.has_excluded_email_domain = false

    union all

    select
        'int_hubspot_marketing_events' as source,
        count(*) as num_rows
    from {{ ref('int_hubspot_marketing_events') }} as e
        inner join {{ ref('int_account_users') }} as u
            on u.hubspot_id = e.hubspot_id
    where event_action is not null
        and e.event_action != 'event_registered'
        and e.event_at::date = current_date()
        and u.has_excluded_email_domain = false

    union all

    select
        'int_hubspot_list_memberships_events' as source,
        count(*) as num_rows
    from {{ ref('int_hubspot_list_memberships_events') }} as e
        inner join {{ ref('int_account_users') }} as u
            on u.hubspot_id = e.hubspot_id
    where e.event_action is not null
        and e.event_at::date = current_date()
        and u.has_excluded_email_domain = false

    union all

    select
        'int_hubspot_form_submission_events' as source,
        count(*) as num_rows
    from {{ ref('int_hubspot_form_submission_events') }} as e
        inner join {{ ref('int_account_users') }} as u
            on u.hubspot_id = e.hubspot_id
    where e.event_action is not null
        and e.event_at::date = current_date()
        and u.has_excluded_email_domain = false

    union all

    select
        'stg_hubspot_deel__event_flow_started' as source,
        count(*) as num_rows
    from {{ ref('stg_hubspot_deel__event_flow_started') }} as e
        inner join {{ ref('int_account_users') }} as u
            on u.hubspot_id = e.hubspot_id
    where e.event_flow_name is not null
        and e.event_at::date = current_date()
        and u.has_excluded_email_domain = false
),

modeled as (
    select
        case
            when e.event_category = 'webinar' and e.event_action != 'event_registered' then 'int_hubspot_webinar_events'
            when e.event_category = 'navattic_demo' then 'stg_hubspot_deel__event_flow_started'
            when e.event_action in ('signup_completed', 'event_attended') then 'int_hubspot_marketing_events'
            when e.event_action in ('list_uploaded', 'content_syndication_engaged') then 'int_hubspot_list_memberships_events'
            when e.event_action in ('content_downloaded', 'form_submitted') then 'int_hubspot_form_submission_events'
        end as source,
        count(*) as num_rows
    from {{ ref('int_account_user_events') }} as e
        inner join {{ ref('int_account_users') }} as u
            on e.account_user_id = u.account_user_id
    where e.event_at::date = current_date()
        and source is not null
    group by 1
)

select
    m.*,
    b.num_rows
from base as b
    left join modeled as m
        on b.source = m.source
where m.num_rows != b.num_rows
