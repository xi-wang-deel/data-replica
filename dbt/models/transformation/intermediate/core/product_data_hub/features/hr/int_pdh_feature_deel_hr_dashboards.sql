-- int_pdh_feature_deel_hr_dashboards.sql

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

events as (
    select
        coalesce(org.organization_id, events.organization_id)::number as organization_id,
        events.event_uuid as event_id,
        events.event_at::date as event_date
    from {{ ref('int_amplitude_events') }} as events
        left join {{ ref('stg_deel_public__organizations') }} as org
            on events.organization_uuid = org.organization_uuid
    where
        ((
            contains(lower(events.page_url), 'analytics')
            and not contains(lower(events.page_url), 'reports')
        )
        or contains(lower(events.page_url), 'dashboards'))
        and events.page_domain = 'app.deel.com' -- there are also dashboards in admin
        and events.combined_profile_id is not null

        -- exclude deel_internal except for whitelisted events
        and (
            events.is_deel_internal = false
            or (
                events.is_deel_internal = true
                and events.event_action in
                (
                    'Download report',
                    'Edit columns',
                    'Reports - People List > View as a Report > Download report > Toggle List',
                    'CTA',
                    'Reports - People List > View as a Report > Download report > Download CSV',
                    'Reports - People List > View as a Report > Edit columns',
                    'Generate report',
                    'Create report',
                    'Salary Insights Info',
                    'Avatar',
                    'Click on the People BETA button in the sidebar',
                    'Complete Customization',
                    'Toggles',
                    'Open Employee View',
                    'Open Report',
                    'Dropdown Menu',
                    'Switch Search Type',
                    'Open Chat',
                    'Click on article',
                    'Reports - People List > View as a Report > Download report > Download PDF > Confirm Download',
                    'People List - View as a Report',
                    'Notifications',
                    'Click on Individual Notification CTA',
                    'Click on Notification Menu CTA',
                    'Start your estimate',
                    'Group Switcher Settings',
                    'Rate',
                    'Search Suggestion Selected',
                    'Toggles changed',
                    'Top Hired Roles Info',
                    'People List - Invocation',
                    'Global Hiring Trends Info',
                    'Checklist',
                    'Choose Profile Account Type Switcher',
                    'Learn more',
                    'Show filter results',
                    'Reports - People List > View as a Report > Download report > Download PDF > Cancel Download',
                    'User Login',
                    'Close',
                    'Send',
                    'Salary Over Time Info',
                    'Get Started',
                    'Open as Full Screen',
                    'Book a call for Deel HR',
                    'Continue',
                    'Reports - People List > View as a Report > Download report > Download PDF > Open Pop-up',
                    'Language Switch',
                    'Book a call',
                    'Start a Step',
                    'Slide visualised',
                    'Click on Profile Type Switcher',
                    'View Home Page Card',
                    'Start Onboarding Visualized',
                    'Answers selected on each question',
                    'Search',
                    'Open Contract View',
                    'People List - Help & Feedback',
                    'Time per step',
                    'Add a New Group',
                    'Click Seniority Level Filter - Dashboard',
                    'Widget CTA',
                    'Theme Selection',
                    'Click on Start Tour',
                    'Submit',
                    'Start Customization',
                    'Click Country Filter - Dashboard',
                    'Choose a Notification',
                    'Submission confirmation',
                    'Click on CTA',
                    'Click Jobs Filter - Dashboard',
                    'Search Suggestion Cleared',
                    'Click on Hide Icon',
                    'Search People',
                    'Switch Back Initiated',
                    'View Org Chart',
                    'People List - Filter',
                    'Click on Answer Interaction',
                    'Feedback',
                    'Click on Next Tour Step',
                    'Tour Step Visualized',
                    'Expand Deel AI Chat',
                    'Review Due',
                    'Next',
                    'Primary CTA Click',
                    'Open Past Conversation',
                    'Click Compare Button - Dashboard',
                    'Click Organization Settings Card',
                    'Search Closed',
                    'Categories',
                    'Go to profile section',
                    'Click Global Country Filter - Comparison',
                    'Select More Actions',
                    'Click on Create Tag',
                    'Switch Back Confirmation',
                    'See analytics page',
                    'Onboarding Completed',
                    'Click Currency Filter - Dashboard',
                    'Previous',
                    'Add a New Team',
                    'Click on Template Configuration Step',
                    'Details Tab',
                    'Feedback Group',
                    'Incorrect Pincode',
                    'Click Salary Insights Info - Dashboard',
                    'People List - Filter > Show Results',
                    'Go to contract section',
                    'Template Documents',
                    'Switch Tabs',
                    'Click on Load More',
                    'Click on Compliance Documents CTA',
                    'Agreed & Signed',
                    'Try It Out Banner',
                    'Filter by',
                    'Deel AI - Click "Report" button in Deel AI message box',
                    'Click on Setup Mobile App as Two Factor',
                    'Click on Edit Template',
                    'Start Assessment',
                    'Workflow Automation - Close Window',
                    'Scroll more articles',
                    'Group by hierarchy',
                    'Successfully Book a Call',
                    'Click on Add worker account',
                    'Click Comparison Country Filter - Comparison',
                    'Click Comparison Seniority Level Filter - Comparison',
                    '2FA Complete Sign up (Skip 2FA)',
                    'Click Apply Filters - Comparison',
                    'View Statement Details',
                    'Click on Document',
                    'Click on Confirm Login CTA',
                    'Sort',
                    'Filters',
                    'Add a photo',
                    'Click on orphan node from Org Chart',
                    'EOR EA Templates',
                    'Visualize Shield Upgrade Card',
                    'Click Global Hiring Trends Info - Dashboard',
                    'Exit Simulate Role',
                    'Click on back button',
                    'Click on a Document',
                    'Person',
                    'Click on payment tracker card',
                    'Job details Completed',
                    'Click on Create Document',
                    'Next Step',
                    'Click on a different tab',
                    'Open Breakdown View',
                    'Review Requests',
                    'Click on Update Tag',
                    'Go to payments section',
                    'Personal details Completed',
                    'Mark all Notifications as Read',
                    'Click on edit button on employment information card',
                    'Login Timeout',
                    'Workflow Automation - Entry Point',
                    'Answer',
                    'Workflow Automation - Exit Workflow Builder',
                    'Click on Add Documents',
                    'Employee Type Selected',
                    'Compensation and dates Completed',
                    'Contractor Classification',
                    'Follow profile breadcrumb',
                    'Personal Address',
                    'Banner',
                    'View Profile',
                    'Clicks on continue on the select equipment step',
                    'Finish Preview and Save Step',
                    'Pay & Continue',
                    'Click on Document Viewer CTA',
                    'Start Veriff Verification',
                    'Download current worker data',
                    'Click Global Seniority Level Filter - Comparison',
                    'Favorite Report',
                    'Click on Document CTA',
                    'Card CTA',
                    'Confirm Payment',
                    'Push Notification Click',
                    'Click referral link',
                    'Direct Reports Expand',
                    'Personal Details',
                    'Workflow Automation - Create New Workflow',
                    'Configure columns',
                    'Visualize Payroll Options',
                    'View Notification',
                    'Contract Reviewed',
                    'Click on Manage Document CTA',
                    'Click on Manage Tag',
                    'Pay Selected',
                    'Opened',
                    'Open employee drawer from OrgChart',
                    'Compliance Completed',
                    'Document Type for Manual Verification',
                    'Benefits and extras Completed',
                    'Required fields filled for contract draft',
                    'Open delete worker modal',
                    'Workflow Automation - Add Action',
                    'Contract Transitions to Employee',
                    'Click on Discover HRIS',
                    'Visualize Employee Options',
                    'No search results',
                    'Close Popup',
                    'Edit Group Name',
                    'Add Health Insurance Contractor age modal visualized',
                    'Select Security',
                    'Click provide equipment',
                    'Clicks Add coverage button',
                    'Click on Continue for the educational modal',
                    'Click on Authentication CTA',
                    'Click Benefits',
                    'Search results',
                    'Confirmation modal',
                    'Clicks continue on the device status step',
                    'Start End Contract',
                    'Add Expense',
                    'Authentication Successful',
                    'Login Verification Required',
                    'Clicks on add new device',
                    'Ending a contract steps Educational Modal visualized',
                    'Get Deel Card',
                    'Payroll Used',
                    'Start Customisation',
                    'Start create requisition flow',
                    'Withdraw',
                    'Card',
                    'View owned tab',
                    'View Add Expense',
                    'Finish Assessment',
                    'Confirm Withdrawal',
                    'Content',
                    'Teammate Added',
                    'Close Banner',
                    'Open Breakdown Details',
                    'Create policy clicked',
                    'Finish Delivery Options Step',
                    'Suggest widget feedback click',
                    'Confirms add new device',
                    'Click to download receipt',
                    'Create with Deel AI',
                    'Click on Mobile Browser App Extension CTA',
                    'Gender and DOB completed',
                    'Picture Close from X',
                    'Close Orphan Drawer',
                    'Click "Review" button individual contractor',
                    'Coverage type completed',
                    'Deel AI - Click "Submit" button in the Deel AI message report form',
                    'Click on Login Request Approved CTA',
                    'Create Entity',
                    'Finish Document Configuration Step',
                    'Finish Customisation',
                    'Exit Group',
                    'Clicks confirm on provided equipment step',
                    'Profile created',
                    'Click on Document Details Step',
                    'Clicks View Contractor agreement templates button',
                    'Filter perk'
                )

            )
        )
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct events.event_id) as count_dashboard_usage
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
        'count_dashboard_usage_30d' as metric_name,
        coalesce(joined.count_dashboard_usage, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_dashboards'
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
