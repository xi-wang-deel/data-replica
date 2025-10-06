{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"]
) }}

with calculator_header_button as (
    select
        heap_user_id,
        event_timestamp,
        heap_session_id,
        heap_domain,
        heap_page_path,
        event_name
    from {{ ref('events') }}
    where
        event_name = 'Web - Click - Header - Request a demo'
        and heap_page_path = '/employee-cost-calculator'
    order by 2, 3
),

calculator_header_button_demos as (
    select distinct
        e.event_timestamp,
        e.event_name,
        e.heap_event_id,
        e.heap_user_id,
        'Employee Cost Calculator' as product_name
    from calculator_header_button as chb
        left join {{ ref('events') }} as e on chb.heap_user_id = e.heap_user_id
    where
        e.event_name = 'Web - Submit - Request a demo - Book a call'
        and e.event_timestamp > chb.event_timestamp -- the booking event happened after the click event
        and e.heap_domain = 'www.deel.com'
),

eor_header_button as (
    select
        heap_user_id,
        event_timestamp,
        heap_session_id,
        heap_domain,
        heap_page_path,
        event_name
    from {{ ref('events') }}
    where
        event_name = 'Web - Click - Header - Request a demo'
        and heap_page_path = '/employment-comparison'
    order by 2, 3
),

eor_header_button_demos as (
    select distinct
        e.event_timestamp,
        e.event_name,
        e.heap_event_id,
        e.heap_user_id,
        'Global Employment Comparison' as product_name
    from eor_header_button as chb
        left join {{ ref('events') }} as e on chb.heap_user_id = e.heap_user_id
    where
        e.event_name = 'Web - Submit - Request a demo - Book a call'
        and e.event_timestamp > chb.event_timestamp -- the booking event happened after the click event
        and e.heap_domain = 'www.deel.com'
),

salary_insights_header_button as (
    select
        heap_user_id,
        event_timestamp,
        heap_session_id,
        heap_domain,
        heap_page_path,
        event_name
    from {{ ref('events') }}
    where
        event_name = 'Web - Click - Header - Request a demo'
        and heap_page_path = '/salary-insights'
    order by 2, 3
),

salary_insights_header_button_demos as (
    select distinct
        e.event_timestamp,
        e.event_name,
        e.heap_event_id,
        e.heap_user_id,
        'Global Salary Insights' as product_name
    from salary_insights_header_button as chb
        left join {{ ref('events') }} as e on chb.heap_user_id = e.heap_user_id
    where
        e.event_name = 'Web - Submit - Request a demo - Book a call'
        and e.event_timestamp > chb.event_timestamp -- the booking event happened after the click event
        and e.heap_domain = 'www.deel.com'
),

take_home_header_button as (
    select
        heap_user_id,
        event_timestamp,
        heap_session_id,
        heap_domain,
        heap_page_path,
        event_name
    from {{ ref('events') }}
    where
        event_name = 'Web - Click - Header - Request a demo'
        and heap_page_path = '/take-home-pay-calculator'
    order by 2, 3
),

take_home_header_button_demos as (
    select distinct
        e.event_timestamp,
        e.event_name,
        e.heap_event_id,
        e.heap_user_id,
        'Take Home Pay Calculator' as product_name
    from take_home_header_button as chb
        left join {{ ref('events') }} as e on chb.heap_user_id = e.heap_user_id
    where
        e.event_name = 'Web - Submit - Request a demo - Book a call'
        and e.event_timestamp > chb.event_timestamp -- the booking event happened after the click event
        and e.heap_domain = 'www.deel.com'
),

benefits_tool_header_button as (
    select
        heap_user_id,
        event_timestamp,
        heap_session_id,
        heap_domain,
        heap_page_path,
        event_name
    from {{ ref('events') }}
    where
        event_name = 'Web - Click - Header - Request a demo'
        and heap_page_path = '/benefits-tool'
    order by 2, 3
),

benefits_tool_header_button_demos as (
    select distinct
        e.event_timestamp,
        e.event_name,
        e.heap_event_id,
        e.heap_user_id,
        'Benefits tool' as product_name
    from benefits_tool_header_button as chb
        left join {{ ref('events') }} as e on chb.heap_user_id = e.heap_user_id
    where
        e.event_name = 'Web - Submit - Request a demo - Book a call'
        and e.event_timestamp > chb.event_timestamp -- the booking event happened after the click event
        and e.heap_domain = 'www.deel.com'
),

all_header_demos_booked as (
    select *
    from calculator_header_button_demos
    union all
    select *
    from eor_header_button_demos
    union all
    select *
    from salary_insights_header_button_demos
    union all
    select *
    from take_home_header_button_demos
    union all
    select *
    from benefits_tool_header_button_demos
),

final_header_demos as (
    select
        event_timestamp::date as event_date,
        product_name,
        'Header button' as demo_scheduled_from,
        count(distinct heap_user_id) as demos_booked
    from all_header_demos_booked
    group by 1, 2, 3
),

-- Bottom Request a demo button - Demos booked
bottom_request_a_demo_button as (
    select
        heap_user_id,
        heap_session_id,
        heap_event_id,
        event_timestamp,
        heap_domain,
        heap_page_path,
        event_name,
        case
            when event_name = 'Web - Submit - Employee Cost Calculator v2 - Book a call' then 'Employee Cost Calculator'
            when event_name = 'Web - Submit - EOR Comparison tool - Book a call' then 'Global Employment Comparison'
            when event_name = 'Web - Submit - Salary Insights - Book a call' then 'Global Salary Insights'
            when event_name = 'Web - Submit - Take Home Calculator - Book a call' then 'Take Home Pay Calculator'
            when event_name = 'Web - Submit - Benefits Tool - Book a call' then 'Benefits tool'
        end as product_name
    from {{ ref('events') }}
    where event_name in (
        'Web - Submit - Employee Cost Calculator v2 - Book a call',
        'Web - Submit - EOR Comparison tool - Book a call',
        'Web - Submit - Salary Insights - Book a call',
        'Web - Submit - Take Home Calculator - Book a call',
        'Web - Submit - Benefits Tool - Book a call'
    )
    and heap_domain = 'www.deel.com'
    and global_parameter_deel_internal != 'true'
),

final_bottom_button_demos as (
    select
        event_timestamp::date as event_date,
        product_name,
        'Bottom button' as demo_scheduled_from,
        count(distinct heap_user_id) as demos_booked
    from bottom_request_a_demo_button
    group by 1, 2, 3
),

-- Unlock table - Booked a demo events
unlock_table_booked_demos as (
    select
        heap_user_id,
        heap_session_id,
        heap_event_id,
        event_timestamp,
        heap_domain,
        heap_page_path,
        event_name,
        case
            when event_name = 'Web - Submit - EOR Comparison tool - Unlock' then 'Global Employment Comparison'
            when event_name = 'Web - Submit - Salary Insights - Unlock' then 'Global Salary Insights'
        end as product_name
    from {{ ref('events') }}
    where event_name in (
        'Web - Submit - EOR Comparison tool - Unlock',
        'Web - Submit - Salary Insights - Unlock'
    )
    and heap_domain = 'www.deel.com'
    and global_parameter_deel_internal != 'true'
),

final_unlock_table_demos_booked as (
    select
        event_timestamp::date as event_date,
        product_name,
        'Unlock Table' as demo_scheduled_from,
        count(distinct heap_user_id) as demos_booked
    from unlock_table_booked_demos
    group by 1, 2, 3
)

select *
from final_header_demos
union all
select *
from final_bottom_button_demos
union all
select *
from final_unlock_table_demos_booked
