-- rpt_product_adoption_date

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['daily']
) }}

with product_views as (
-- the cta_name value is an array, but to make it compliant with analytics rules, we used a split_to_table function
    select
        events.organization_id,
        case
            when parsed_events.value::string = 'Shield' then 'shield'
            when parsed_events.value::string = 'shield' then 'shield'
            when parsed_events.value::string = 'Accounting Integrations' then 'bookkeeping'
            when parsed_events.value::string = 'Global Payroll' then 'gp'
            when parsed_events.value::string = 'Time Off Slack Plugin' then 'deel_engage'
            when parsed_events.value::string = 'Coworking space' then 'wework'
            when parsed_events.value::string = 'Deel EOR' then 'eor'
            when parsed_events.value::string = 'Equity' then 'equity'
            when parsed_events.value::string = 'Background checks' then 'background_checks'
            when parsed_events.value::string = 'Collaboration integrations' then 'company communications'
            when parsed_events.value::string = 'HRIS integrations' then 'hris'
            when parsed_events.value::string = 'Deel PEO' then 'peo'
            when parsed_events.value::string = 'Equipment inventory' then 'equipment'
            when parsed_events.value::string = 'Calendar integrations' then 'calendar'
            when parsed_events.value::string = 'Deel HR' then 'deel_hr'
            when parsed_events.value::string = 'Deel Contractor Management' then 'ic'
            when parsed_events.value::string = 'Immigration' then 'mobility'
        end as product,
        min(events.event_at) as first_seen,
        max(events.event_at) as last_seen,
        count(distinct events.event_uuid) as number_views
    from
        {{ ref('int_amplitude_events') }} as events,
        lateral split_to_table(replace(replace(replace(cta_name::string, '"', ''), '[', ''), ']', ''), ',') as parsed_events
    where
        events.event_action = 'View Product Recommendation'
        and
        events.cta_name is not null
        and
        events.is_deel_internal = false
        and
        iff(contains(events.cta_name, 'Coworking space') and events.organization_id % 2 = 0, false, true)

    group by
        1, 2
),

product_clicks as (
    select
        organization_id,
        case
            when cta_name::string = 'Shield' then 'shield'
            when cta_name::string = 'shield' then 'shield'
            when cta_name::string = 'Accounting Integrations' then 'bookkeeping'
            when cta_name::string = 'Global Payroll' then 'gp'
            when cta_name::string = 'Time Off Slack Plugin' then 'deel_engage'
            when cta_name::string = 'Coworking space' then 'wework'
            when cta_name::string = 'Deel EOR' then 'eor'
            when cta_name::string = 'Equity' then 'equity'
            when cta_name::string = 'Background checks' then 'background_checks'
            when cta_name::string = 'Collaboration integrations' then 'company communications'
            when cta_name::string = 'HRIS integrations' then 'hris'
            when cta_name::string = 'Deel PEO' then 'peo'
            when cta_name::string = 'Equipment inventory' then 'equipment'
            when cta_name::string = 'Calendar integrations' then 'calendar'
            when cta_name::string = 'Deel HR' then 'deel_hr'
            when cta_name::string = 'Deel Contractor Management' then 'ic'
            when cta_name::string = 'Immigration' then 'mobility'
        end as product,
        min(event_at) as first_clicked,
        max(event_at) as last_clicked,
        count(distinct event_uuid) as number_clicks
    from
        {{ ref('int_amplitude_events') }}
    where
        event_action = 'Click on Product Recommendation'
        and
        is_deel_internal = false
    group by
        1, 2
)


select
    {{ dbt_utils.generate_surrogate_key(['product_views.organization_id', 'product_views.product']) }} as unique_key,
    product_views.organization_id,
    product_views.product,
    product_clicks.organization_id is not null as has_clicked,
    adoption.organization_id is not null as has_adopted,
    has_clicked
    and has_adopted
    and product_views.first_seen < adoption.product_adoption_date
    and product_clicks.first_clicked < adoption.product_adoption_date
        as has_conversion,
    product_views.first_seen,
    product_views.last_seen,
    product_views.number_views,
    product_clicks.first_clicked,
    product_clicks.last_clicked,
    product_clicks.number_clicks,
    adoption.product_adoption_date
from
    product_views
    left join product_clicks
        on
            product_views.organization_id = product_clicks.organization_id
            and product_views.product = product_clicks.product
    left join {{ ref('rpt_product_adoption_date') }} as adoption
        on
            product_views.organization_id = adoption.organization_id
            and product_views.product = adoption.product
