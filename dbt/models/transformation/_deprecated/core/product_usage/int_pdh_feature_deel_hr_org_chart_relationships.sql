-- int_pdh_feature_deel_hr_org_chart_relationships.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
    enabled = false
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

events as (
-- create org structures
    select
        organization_id as organization_id,
        created_at::date as event_date,
        'ORGSTRUCTURE_' || hris_org_structure_id as event_id
    from {{ ref('stg_deel_public__hris_org_structures') }}
    where org_structure_type = 'DEFAULT' -- get only the ones that the org actually used as activity

    union all

    -- assigned a position - usage of org structures
    select
        hos.organization_id as organization_id,
        hp.created_at::date as event_date,
        'POSITION_' || hp.hris_position_id as event_id
    from {{ ref('stg_deel_public__hris_positions') }} as hp
        inner join {{ ref('stg_deel_public__hris_teams') }} as ht
            on hp.hris_team_id = ht.hris_team_id
        inner join {{ ref('stg_deel_public__hris_org_structures') }} as hos
            on ht.hris_org_structure_id = hos.hris_org_structure_id

    union all

    -- create a relationships
    select
        organization_id as organization_id,
        created_at::date as event_date,
        'RELTYPE_' || hris_relationship_type_id as event_id
    from {{ ref('stg_deel_public__hris_relationship_types') }}
    where is_default = false -- get only the ones that the org actually used as activity

    union all

    -- usage of relationships
    select
        organization_id as organization_id,
        created_at::date as event_date,
        'RELATIONSHIP_' || hris_relationship_id as event_id
    from {{ ref('int_deel_hr__hris_relationships') }}

    union all

    -- usage of org chart - original query
    select
        profiles.last_organization_id as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as event_id -- event_uuid is already a UUID, globally unique
    from {{ ref('int_amplitude_events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
    where
        contains(events.page_url, 'organization-chart')

        -- exclude deel_internal except for whitelisted events
        and (
            events.is_deel_internal = false
            or (
                events.is_deel_internal = true
                and events.event_action in
                (

                    'Click on Add Manager',
                    'Confirm Assigned Manager',
                    'Continue Assigning Manager',
                    'Click on Assign Manager from Org Chart',
                    'Click on Add worker account',
                    'Start Assigning Manager',
                    'Edit worker relation assignment',
                    'Click on Export',
                    'Group By Reporters',
                    'Find me',
                    'Choose a Group',
                    'Rate',
                    'Assign Manager To Orphan',
                    'Search Results Opened',
                    'Choose Profile Account Type Switcher',
                    'Select Group By',
                    'Settings',
                    'User Login',
                    'Click on Hide Icon',
                    'Send',
                    'Click on Individual Notification CTA',
                    'Select Filters',
                    'Group Switcher Settings',
                    'Send Message',
                    'Open Chat',
                    'Click Help and Resources',
                    'Added Orphan To Group',
                    'Close',
                    'Checklist',
                    'Click on Notification Menu CTA',
                    'Closed',
                    'Save settings',
                    'Assign worker relation',
                    'Click on Dropdown',
                    'Filter',
                    'Switch Search Type',
                    'Click on Profile Type Switcher',
                    'Search Suggestion Selected',
                    'Language Switch',
                    'Start a Step',
                    'Visualised',
                    'Onboarding Completed',
                    'Add a New Group',
                    'Orgchart with vacant positions',
                    'Open position drawer from OrgChart',
                    'Click on Load More',
                    'Click on Discover HRIS',
                    'Start Uploading documents',
                    'Open Past Conversation',
                    'Set Zoom Value',
                    'Expand Deel AI Chat',
                    'Add a photo',
                    'Document Type for Manual Verification',
                    'Click referral link',
                    'Start Veriff Verification',
                    'Click on CTA',
                    'Answer',
                    'Search Suggestion Cleared',
                    'Canceled Change Email Flow',
                    'Scroll Depth',
                    'Click on the People BETA button in the sidebar'


                )
            )
        )
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct events.event_id) as count_org_chart_uses_30d
    from spine
        left join events
            on
                spine.organization_id = events.organization_id
                and events.event_date between spine.reporting_date::date - 30 and spine.reporting_date::date
    where
        spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_org_chart_uses_30d' as metric_name,
        coalesce(joined.count_org_chart_uses_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_org_chart_relationships'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final
