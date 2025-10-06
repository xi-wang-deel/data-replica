-- int_pdh_feature_deel_hr_custom_reports.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

reports as (
-- created reports (backend creation event)
    select
        profile.last_organization_id as organization_id,
        custom_data.created_at::date as event_date,
        custom_data.custom_data_reports_id::varchar as data_id
    from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on custom_data.profile_id = profile.profile_id

    union all

    -- frontend events: views, downloads, and page views
    select
        coalesce(org.organization_id, events.organization_id)::number as organization_id,
        events.event_at::date as event_date,
        events.event_uuid as data_id
    from {{ ref('int_amplitude_events') }} as events
        left join {{ ref('stg_deel_public__organizations') }} as org
            on events.organization_uuid = org.organization_uuid
    where
        (
            lower(events.event_action) in ('view as a report', 'download report')
            or contains(lower(events.page_url), 'analytics/reports')
        )
        and events.page_domain = 'app.deel.com'

        -- exclude deel_internal except for whitelisted events
        and (
            events.is_deel_internal = false
            or (
                events.is_deel_internal = true
                and events.event_action in
                (

                    'Download Report',
                    'Download report',
                    'Edit columns',
                    'Select report frequency',
                    'Create report',
                    'Generate report',
                    'Rate',
                    'Native Reports - Save Report',
                    'User Login',
                    'Choose Profile Account Type Switcher',
                    'Click to expand a variance',
                    'Close',
                    'Click on Individual Notification CTA',
                    'View variances',
                    'Apply Filter',
                    'Send',
                    'Click on Notification Menu CTA',
                    'Run query',
                    'EORVariancesActions.ClickOnEmployee',
                    'Group Switcher Settings',
                    'Complete Customization',
                    'Search People',
                    'Language Switch',
                    'Start Customization',
                    'Start Onboarding Visualized',
                    'Open Contract View',
                    'Open Past Conversation',
                    'Select example',
                    'Click on Start Tour',
                    'Click on Load More',
                    'Expand Deel AI Chat',
                    'Click on Profile Type Switcher',
                    'Click on Pop Up CTA',
                    'Notifications',
                    'Onboarding Completed',
                    'Click on CTA',
                    'Checklist',
                    'Open as Full Screen',
                    'Search Suggestion Cleared',
                    'Search Closed',
                    'Theme Selection',
                    'Tour Step Visualized',
                    'Click on Next Tour Step',
                    'Deel AI - Click "Report" button in Deel AI message box',
                    'Click on Hide Icon',
                    'Successfully Book a Call',
                    'Switch Back Initiated',
                    'Download DQL report',
                    'Visualised',
                    'Learn more',
                    'Closed',
                    'Switch Back Confirmation',
                    'Compare to same cycle last month',
                    'Add a New Group',
                    'Answer',
                    'Start a Step'
                )
            )
        )
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct reports.data_id) as count_custom_reports_30d
    from spine
        left join reports
            on
                spine.organization_id = reports.organization_id
                and reports.event_date between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_custom_reports_30d' as metric_name,
        coalesce(joined.count_custom_reports_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_custom_reports'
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
