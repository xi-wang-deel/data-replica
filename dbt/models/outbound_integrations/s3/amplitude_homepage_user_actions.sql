-- amplitude_homepage_user_actions.sql

{{
    config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_daily']
    )
}}

with events as (
    select
        event_uuid,
        user_id,
        profile_id::number as profile_id,
        session_id,
        event_at,
        event_type,
        page_path,
        widget_name,
        menu_button,
        cta_name,
        account_type,
        is_deel_internal
    from {{ ref('int_amplitude_events') }}
    where
        event_at >= current_date - interval '30 day'
        and account_type = 'CLIENT'
        and not is_deel_internal
        and page_path = '/'
),

home_page_visits as (
    select
        user_id,
        profile_id,
        session_id,
        event_at as homepage_at
    from events
    where event_type = 'Page View'
),

next_events as (
    select
        h.user_id,
        h.profile_id,
        e.widget_name,
        e.menu_button,
        e.cta_name
    from home_page_visits as h
        inner join events as e
            on
                h.user_id = e.user_id
                and h.session_id = e.session_id
                and h.homepage_at < e.event_at
),

unioned_actions as (
    select
        user_id,
        profile_id,
        case
            when widget_name = 'Todo' then concat('Todo - ', cta_name)
            else widget_name
        end as action,
        case
            when widget_name = 'Todo' then 'For You Today'
            else 'Widget'
        end as action_type
    from next_events
    where widget_name is not null

    union all

    select
        user_id,
        profile_id,
        menu_button as action,
        'Menu' as action_type
    from next_events
    where menu_button is not null
),

action_counts as (
    select
        user_id,
        profile_id,
        action,
        action_type,
        count(*) as action_count,
        row_number() over (
            partition by user_id, profile_id, action_type
            order by count(*) desc
        ) as rank_within_user_profile
    from unioned_actions
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'user_id',
            'profile_id',
            'rank_within_user_profile'
        ]) }} as unique_key,
        user_id,
        profile_id,
        action,
        action_type,
        action_count,
        rank_within_user_profile
    from action_counts
    where rank_within_user_profile <= 5
)

select object_construct(*) as data
from final
