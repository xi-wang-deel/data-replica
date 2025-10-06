-- int_deel_hr__profile_org_chart_events_daily.sql

{{ config(
    materialized = 'table',
    unique_key = ['unique_key'],
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with

org_chart_events_by_profile as (
    select
        coalesce(events.organization_id, orgs.organization_id, profiles.last_organization_id) as organization_id,
        coalesce(events.user_id, profiles.user_id) as user_id,
        coalesce(events.profile_id, profiles.profile_id) as profile_id,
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
            when events.event_type in (
                'Org Chart - Expand Direct Reports',
                'Org Chart - Close Orphan Drawer',
                'Org Chart - Click on Zoom',
                'Org Chart - Search Launched',
                'Org Chart - Click on orphan node from Org Chart',
                'Org Chart - Group By Structure',
                'Org Chart - Click on Add Manager',
                'Org Chart - Search Person Highlight',
                'Org Chart - Choose Manager Card',
                'Org Chart - Confirm Assigned Manager',
                'Org Chart - Collapse or Expand All',
                'Org Chart - Click on Add worker account',
                'Org Chart - Click on Export',
                'Org Chart - Add Filter',
                'Org Chart - Minimap Interaction',
                'Org Chart - Click on Add Orphan To Group',
                'Org Chart - Click on Find Me CTA'
            ) then
                events.event_uuid
        end) as count_key_actions_events


    from {{ ref('int_amplitude_events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
        left join {{ ref('base_organization') }} as orgs
            on events.organization_uuid = orgs.organization_uuid
        left join {{ ref('stg_deel_public__users') }} as users
            on events.user_uuid = users.user_uuid

    where
        events.is_deel_internal = false
        and events.event_product = 'Org Chart'
        and contains(events.page_path, '/organization-chart')
      and not contains(events.event_type, 'Exit')

    group by all

),

final as (
    select
        org_chart_events_by_profile.organization_id,
        org_chart_events_by_profile.user_id,
        org_chart_events_by_profile.profile_id,
        org_chart_events_by_profile.event_date,
        org_chart_events_by_profile.has_active_contracts_on_date,
        org_chart_events_by_profile.count_total_org_chart_events,
        org_chart_events_by_profile.count_key_actions_events,
        array_agg(act.contract_id) as contract_ids,
        array_agg(distinct act.hris_profile_id) as hris_profile_ids
    from org_chart_events_by_profile
        left join {{ ref('int_contract_activity_daily') }} as act
            on
                org_chart_events_by_profile.organization_id = act.organization_id
                and org_chart_events_by_profile.profile_id = act.worker_profile_id
                and org_chart_events_by_profile.event_date = act.date
                and act.is_active_on_date
                and org_chart_events_by_profile.has_active_contracts_on_date
    group by all
)

select
       {{ dbt_utils.generate_surrogate_key(
            ['final.event_date',  'final.profile_id',  'final.user_id',  'final.organization_id']
        ) }} as unique_key,
    *
from final
