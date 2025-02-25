-- rpt_big_dot_gtm_pipeline.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
    enabled = False
) }}

------------------------------
-- importing CTEs
------------------------------

with big_dot_courses as (
    select *
    from {{ ref('stg_google_sheets_deel__big_dot_course_activity') }}
),

big_dot_course_product_mapping as (
    select *
    from {{ ref('int_big_dot_course_product_mapping') }}
),

gong_call_opp_conversion as (
    select *
    from {{ ref('int_gong_call_opp_conversion') }}
),

------------------------------
-- Transformations
------------------------------

course_call_opp_base as ( -- create base layer for courses, calls, keywords, and opps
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
        cwo.call_tracker_name = bdc.keyword and cwo.count_call_tracker > 0 as is_call_tracker_used,
        cwo.call_start_date,

        -- opps
        cwo.opportunity_id,
        cwo.is_opportunity_won,
        cwo.product_code,
        cwo.product_code = bdcpm.product_parsed as is_product_code_match

    from
        big_dot_courses as bdc
        left join big_dot_course_product_mapping as bdcpm
            on bdc.unique_course_id = bdcpm.unique_course_id
        left join gong_call_opp_conversion as cwo
            on
                bdc.user_email_address = cwo.email_address
                and bdc.enrollment_date <= cwo.call_start_date -- only include calls/opps where the call started after the class was enrolled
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
    from course_call_opp_base
    group by 1, 2, 3, 4
),

course_call_aggregation as ( -- aggregate call level to course level
    select
        unique_course_id,
        user_email_address,
        count(distinct call_id) as count_calls,
        count(distinct iff(is_call_tracker_used = true, call_id, null)) as count_calls_with_call_tracker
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
        )) as count_opportunities_won_with_call_tracker,
        count(distinct iff(is_product_code_match = true, opportunity_id, null)) as count_opportunities_with_product_match,
        count(distinct iff(
            is_opportunity_won = true
            and is_product_code_match = true,
            opportunity_id, null
        )) as count_opportunities_won_with_product_match
    from course_call_opp_base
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
        bdc.product,
        bdc.final_score,
        bdc.course_progress,
        bdc.training_material_time,
        cca.count_calls,
        cca.count_calls_with_call_tracker,
        coa.count_opportunities_total,
        coa.count_opportunities_won,
        coa.count_opportunities_total_with_call_tracker,
        coa.count_opportunities_won_with_call_tracker,
        coa.count_opportunities_with_product_match,
        coa.count_opportunities_won_with_product_match,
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
