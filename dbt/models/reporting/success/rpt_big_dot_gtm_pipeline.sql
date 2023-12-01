-- rpt_big_dot_gtm_pipeline.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['bi_daily']
) }}

------------------------------
-- importing CTEs
------------------------------

with big_dot_courses as (
    select *
    from {{ ref('stg_google_sheets_deel__big_dot_course_activity') }}
),

gong_calls as (
    select *
    from {{ ref('stg_gong_data_cloud__calls') }}
),

gong_users as (
    select *
    from {{ ref('stg_gong_data_cloud__users') }}
),

gong_call_conversation_contexts as (
    select *
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }}
    where object_type = 'opportunity' -- filter for only opportunity objects
),

gong_conversation_trackers as (
    select
        ct.*,
        t.*
    from
        {{ ref('stg_gong_data_cloud__conversation_trackers') }} as ct
        left join {{ ref('stg_gong_data_cloud__trackers') }} as t
            on t.tracker_id = ct.tracker_id
        inner join big_dot_courses as bd -- filter out records where we do not reference the phrase/keyword in a course
            on t.tracker_name = bd.keyword
),

------------------
-- Transformations

-- Gong

call_transformed as ( -- join call data to objects to get opp id, bring in tracker and phrase info per call, max aggregation used to remove duplicates due to multiple opps tied to a call
    select
        gc.conversation_id as call_id,
        gcco.object_id as opportunity_id,
        gu.email_address,
        gct.tracker_type as call_tracker_type,
        gct.tracker_name as call_tracker_name,
        gc.effective_start_date as call_started_date,
        max(gct.count_tracker) as count_call_tracker -- use max aggregation as its more efficient than avg
    from
        gong_calls as gc
        inner join gong_users as gu
            on gc.owner_id = gu.user_id
        left join gong_call_conversation_contexts as gcco
            on gc.conversation_key = gcco.conversation_key
        left join gong_conversation_trackers as gct
            on gc.conversation_key = gct.conversation_key
    group by 1, 2, 3, 4, 5, 6
),

call_with_opportunity as ( -- use the parsed opp id to bring opp results to call level data
    select
        ct.*,
        o.is_won as is_opportunity_won
    from
        call_transformed as ct
        left join {{ ref('stg_salesforce_deel__opportunities') }} as o
            on ct.opportunity_id = o.opportunity_id
),

base_granularity as ( -- create base layer for courses, calls, keywords, and opps
    select
        -- courses
        bdc.unique_course_id,
        bdc.user_email_address,
        bdc.user_segment,
        bdc.region,
        bdc.direct_manager,
        bdc.manager_email,
        bdc.course_name,
        bdc.course_enrollment_status,
        bdc.keyword,
        bdc.final_score,
        bdc.course_progress,
        bdc.training_material_time,
        bdc.is_course_required,
        bdc.is_course_completed,
        bdc.enrollment_date,
        bdc.completion_date,
        bdc.course_first_access_date,
        bdc.course_last_access_date,

        -- calls
        cwo.call_id,
        cwo.call_tracker_name,
        cwo.call_tracker_type,
        cwo.count_call_tracker,
        cwo.count_call_tracker > 0 as is_call_tracker_used,
        cwo.call_started_date,

        -- opps
        cwo.opportunity_id,
        cwo.is_opportunity_won

    from
        big_dot_courses as bdc
        left join call_with_opportunity as cwo
            on
                bdc.user_email_address = cwo.email_address
                and bdc.keyword = cwo.call_tracker_name
                and bdc.enrollment_date <= cwo.call_started_date -- only include calls/opps where the call started after the class was enrolled
),

-------------------------
-- aggregations of base layer

call_aggregation as ( -- aggregate by call to avg the count call tracker -- removes duplication from opps
    select
        unique_course_id,
        user_email_address,
        call_id,
        is_call_tracker_used,
        max(count_call_tracker) as count_call_tracker
    from base_granularity
    group by 1, 2, 3, 4
),

course_call_aggregation as ( -- aggregate call level to course level
    select
        unique_course_id,
        user_email_address,
        count(distinct call_id) as count_calls,
        count(distinct iff(is_call_tracker_used = true, call_id, null)) as count_calls_with_call_tracker,
        sum(count_call_tracker)::int as count_call_tracker
    from call_aggregation
    group by 1, 2
),

course_opp_aggregation as ( -- aggregate oppurtunities to course level
    select
        unique_course_id,
        user_email_address,
        count(distinct opportunity_id) as count_opportunities_total,
        count(distinct iff(is_call_tracker_used = true, opportunity_id, null)) as count_opportunities_total_with_call_tracker,
        count(distinct iff(is_opportunity_won = true, opportunity_id, null)) as count_opportunities_won,
        count(distinct iff(
            is_opportunity_won = true
            and is_call_tracker_used = true,
            opportunity_id, null
        )) as count_opportunities_won_with_call_tracker
    from base_granularity
    group by 1, 2
),

-- Joined all transformations together

final as ( -- join courses, opps stats, and call states at course level
    select
        bdc.unique_course_id,
        bdc.user_email_address,
        bdc.user_segment,
        bdc.region,
        bdc.direct_manager,
        bdc.manager_email,
        bdc.course_name,
        bdc.course_enrollment_status,
        bdc.keyword,
        bdc.final_score,
        bdc.course_progress,
        bdc.training_material_time,
        cca.count_calls,
        cca.count_call_tracker,
        cca.count_calls_with_call_tracker,
        coa.count_opportunities_total,
        coa.count_opportunities_won,
        coa.count_opportunities_total_with_call_tracker,
        coa.count_opportunities_won_with_call_tracker,
        bdc.is_course_required,
        bdc.is_course_completed,
        bdc.enrollment_date,
        bdc.completion_date,
        bdc.course_first_access_date,
        bdc.course_last_access_date
    from
        big_dot_courses as bdc
        left join course_call_aggregation as cca
            on bdc.unique_course_id = cca.unique_course_id
        left join course_opp_aggregation as coa
            on bdc.unique_course_id = coa.unique_course_id
)

select *
from final
