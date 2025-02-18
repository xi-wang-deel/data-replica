-- int_deel_hr__user_org_chart_events_daily.sql

{{ config(
    materialized = 'table',
    unique_key = ['unique_key'],
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with

final as (
    select
        coalesce(events.organization_id, orgs.organization_id, profiles.last_organization_id) as organization_id,
        coalesce(events.user_id, profiles.user_id) as user_id,
        events.event_at::date as event_date,
        sum(case when exists (
            select 1
            from {{ ref('int_contract_activity_daily') }} as act
            where
                coalesce(events.organization_id, orgs.organization_id, profiles.last_organization_id) = act.organization_id
                and events.profile_id = act.worker_profile_id
                and events.event_at::date = act.date
                and act.is_active_on_date
        ) then 1 end) > 0 as has_active_contracts_on_date,
        count(events.event_uuid) as count_total_org_chart_events,
        count(case
            when events.event_type = 'Org Chart - Add Filter'
                then events.event_uuid
        end) as count_filter_events,
        count(case
            when events.event_type = 'Org Chart - Search Launched'
                then events.event_uuid
        end) as count_search_events,
        count(case
            when events.event_type = 'Org Chart - Group By Structure'
                then events.event_uuid
        end) as count_group_by_events,
        count(case
            when
                events.event_type in (
                    'Org Chart - Search Person Highlight',
                    'Org Chart - Open employee drawer from OrgChart'
                )
                then events.event_uuid
        end) as count_open_profile_events,
        count_filter_events
        + count_search_events
        + count_group_by_events
        + count_open_profile_events as count_key_actions_events

    from {{ ref('int_amplitude_events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
        left join {{ ref('base_organization') }} as orgs
            on events.organization_uuid = orgs.organization_uuid
        left join {{ ref('stg_deel_public__users') }} as users
            on events.user_uuid = users.user_uuid

    where
        events.is_deel_internal = false
        and contains(events.page_path, '/organization-chart')

    group by all

)

select
       {{ dbt_utils.generate_surrogate_key(
            ['final.event_date',  'final.user_id',  'final.organization_id']
        ) }} as unique_key,
    *
from final
