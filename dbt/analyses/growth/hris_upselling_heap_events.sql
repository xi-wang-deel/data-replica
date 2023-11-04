{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with hris_events as (
-- Home page - banner events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'home_page_banner' as upselling_flow
    from {{ ref('events') }}
    where
        (
            event_name = 'App - View - Banner - Visualised' -- banner visualised
            or event_name = 'App - Click - Banner - Learn more'
        ) -- click on Learn more
        and parameter_slide_name = 'Hris'
        and heap_page_path in ('/')
        and heap_domain = 'app.deel.com'
        and global_parameter_env = 'prod'

    union all

    -- Home page - Educational Modal events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'home_page_banner' as upselling_flow
    from {{ ref('events') }}
    where
        (
            event_name = 'App - View - Educational Modal - Visualised' -- click on the Book a call educational modal
            or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
        )
        and (parameter_source = 'Banner' or parameter_source = 'Hris Home Banner')
        and parameter_product = 'HRIS analytics'
        and heap_page_path in ('/')
        and heap_domain = 'app.deel.com'
        and global_parameter_env = 'prod'

    union all

    -- Perks and Extras - All - Banner events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'perks_and_extras_all' as upselling_flow
    from {{ ref('events') }}
    where
        (
            event_name = 'App - View - Banner - Visualised' -- banner visualised
            or event_name = 'App - Click - Banner - Learn more' -- click on Learn more
        )
        and parameter_slide_name = 'HRIS roots'
        and heap_page_path in ('/perks-and-extras')
        and heap_domain = 'app.deel.com'
        and global_parameter_env = 'prod'

    union all

    -- Perks and Extras - All - Educational modal
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'perks_and_extras_all' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Educational Modal - Visualised' -- educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Banner' or parameter_product = 'HRIS analytics')
    and heap_page_path in ('/perks-and-extras')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Perks and Extras - Plugins
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'perks_and_extras_plugins' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Banner - Visualised' -- banner visualised
        or event_name = 'App - Click - Banner - Learn more' -- click on Learn more
    )
    and parameter_slide_name = 'HRIS roots'
    and heap_page_path in ('/app-store/plugins')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'perks_and_extras_plugins' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Educational Modal - Visualised' -- educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Banner' or parameter_product = 'HRIS analytics')
    and heap_page_path in ('/app-store/plugins')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    --Google integration - banner - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'google_integration' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Banner - Visualised' -- banner visualised
        or event_name = 'App - Click - Banner - Learn more' -- click on Learn more
    )
    and (parameter_slide_name = 'Google workspace')
    and lower(heap_page_path) like ('%googleworkspace%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    --Google integration - Educational modal - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'google_integration' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Educational Modal - Visualised' -- educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Google workspace' or parameter_product = 'HRIS analytics')
    and lower(heap_page_path) like ('%googleworkspace%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Analytics overview - Banner - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'analytics_overview' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Banner - Visualised' -- banner visualised
        or event_name = 'App - Click - Banner - Learn more' -- click on Learn more
    )
    and parameter_slide_name = 'HRIS analytics'
    and heap_page_path in ('/analytics/overview', '/reports/overview')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Analytics overview - Education modal - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'analytics_overview' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Educational Modal - Visualised' -- educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Banner' or parameter_product = 'HRIS analytics')
    and heap_page_path in ('/analytics/overview', '/reports/overview')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Analytics - reports - Banner - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'analytics_reports' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Banner - Visualised' -- banner visualised
        or event_name = 'App - Click - Banner - Learn more' -- click on Learn more
    )
    and parameter_slide_name = 'HRIS analytics'
    and heap_page_path in ('/analytics/list')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Analytics - reports - Educational modal - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'analytics_reports' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Educational Modal - Visualised' -- educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Banner' or parameter_product = 'HRIS analytics')
    and heap_page_path in ('/analytics/list')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Direct manager - Upselling cards - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'direct_manager' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Upselling - Slide visualised' -- Card visualised
        or event_name = 'App - Click - Upselling - Show me' -- click on Show me
    )
    and parameter_slide_name = 'HRIS Paywall'
    and heap_page_path like ('%/people%') and heap_page_path not like ('%/documents%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Direct manager - Upselling cards - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'direct_manager' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - Click - Educational Modal - Visualised' --  Educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Card' or parameter_product = 'HRIS analytics')
    and heap_page_path like ('%/people%') and heap_page_path not like ('%/documents%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Custom documents - Uppselling card - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        null as parameter_source,
        null as parameter_product,
        parameter_slide_name,
        'custom_documents' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - View - Upselling - Slide visualised' -- Card visualised
        or event_name = 'App - Click - Upselling - Show me' -- click on Show me
    )
    and parameter_slide_name = 'HRIS Paywall'
    and heap_page_path like ('%/people%') and heap_page_path like ('%/documents%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    -- Custom documents - Uppselling card - events
    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        parameter_product,
        null as parameter_slide_name,
        'custom_documents' as upselling_flow
    from {{ ref('events') }}
    where (
        event_name = 'App - Click - Educational Modal - Visualised' --  Educational modal visualised
        or event_name = 'App - Click - Educational Modal - CTA' -- click on the Book a call educational modal
    )
    and (parameter_source = 'Card' or parameter_product = 'HRIS analytics')
    and heap_page_path like ('%/people%') and heap_page_path like ('%/documents%')
    and heap_domain = 'app.deel.com'
    and global_parameter_env = 'prod'

    union all

    select
        heap_event_id,
        event_name,
        event_timestamp,
        heap_domain,
        heap_page_path,
        global_parameter_user_id,
        global_parameter_account,
        parameter_organization_id,
        parameter_source,
        null as parameter_product,
        null as parameter_slide_name,
        case
            when heap_page_path = '/' then 'home_page_banner'
            when heap_page_path = '/perks-and-extras' then 'perks_and_extras_all'
            when heap_page_path = '/app-store/plugins' then 'perks_and_extras_plugins'
            when heap_page_path like ('%googleworkspace%') or parameter_source = 'Google workspace' then 'google_integration'
            when heap_page_path = '/analytics/overview' then 'analytics_overview'
            when heap_page_path = '/analytics/list' then 'analytics_reports'
            when heap_page_path like ('%/people%') and heap_page_path not like ('%/documents%') then 'direct_manager'
            when heap_page_path like ('%/people%') and heap_page_path like ('%/documents%') then 'custom_documents'
        end as upselling_flow
    from {{ ref('events') }}
    where
        event_name = 'App - Click - HRIS Upselling - Book a call' -- Booked a call
        and heap_domain = 'app.deel.com'
        and global_parameter_env = 'prod'
        and global_parameter_deel_internal = 'false'
)

select
    *,
    case
        when event_name in ('App - View - Banner - Visualised', 'App - View - Upselling - Slide visualised') then 'Banner or Card - Visualised'
        when event_name in ('App - Click - Banner - Learn more', 'App - Click - Upselling - Show me') then 'Banner or Card - Clicked'
        when event_name = 'App - View - Educational Modal - Visualised' then 'Educational Modal - Visualised'
        when event_name = 'App - Click - Educational Modal - CTA' then 'Educational Modal - Clicked'
        when event_name = 'App - Click - HRIS Upselling - Book a call' then 'Demo booked'
    end as funnel_steps,
    case
        when funnel_steps = 'Banner or Card - Visualised' then 1
        when funnel_steps = 'Banner or Card - Clicked' then 2
        when funnel_steps = 'Educational Modal - Visualised' then 3
        when funnel_steps = 'Educational Modal - Clicked' then 4
        when funnel_steps = 'Demo booked' then 5
    end as funnel_steps_number
from hris_events
where event_timestamp::date >= '2023-01-23'
