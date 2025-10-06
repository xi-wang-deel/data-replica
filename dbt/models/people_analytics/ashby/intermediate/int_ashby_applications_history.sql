-- int_ashby_applications_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with applications as ( -- Brings information of each application a candidate made. A candidate can have multiple applications
    select
        application_id,
        job_id,
        candidate_id,
        resume_id,
        source_id,
        application_status,
        process_status,
        current_interview_stage_id,
        archive_reason_id,
        last_active_interview_stage_id,
        application_created_at,
        application_updated_at,
        process_status_due_at,
        last_activity_at

    from {{ ref('stg_ashby_deel__applications') }}
),


candidates as ( -- Brings general information about the candidates
    select
        cd.candidate_id,
        cd.candidate_name,
        cd.candidate_last_company,
        cd.candidate_last_position,
        cd.candidate_city_name,
        cd.candidate_region_name,
        cd.candidate_country_name,
        cd.candidate_data_created_at,
        cd.candidate_data_updated_at

    from {{ ref('int_ashby_candidates') }} as cd
),

scores as ( -- This CTE brings information about the overall candidate recommendation for a given application. The notes go from 1 - Strong no, to 4 - Strong yes
    select
        application_history_id,
        round(avg(overall_recommendation), 2) as avg_recommendation -- more than 1 user can submit a recommendation, so we will take the average of them

    from {{ ref('stg_ashby_deel__scorecards_submission') }}
    group by all
),

jobs as ( -- Each application is tied to a job. This CTE brings the info for each job
    select
        job_id,
        author_id,
        author_name as job_author_name,
        author_global_role as job_author_global_role,
        team_name,
        team_depth,
        level_1_team,
        level_2_team,
        level_3_team,
        level_4_team,
        level_5_team,
        level_6_team,
        team_route,
        team_top_level,
        job_title,
        job_status,
        employment_type,
        is_confidential as is_job_confidential,
        job_created_at,
        job_updated_at,
        closed_at,
        opened_at
    from {{ ref('int_ashby_jobs') }}
),

interviews as ( -- This CTE brings information about each stage of interviews
    select
        interview_stage_id,
        interview_stage_title,
        stage_type as interview_stage_type
    from {{ ref('stg_ashby_deel__interview_stages') }}
),

archive_reasons as ( -- When an application is archived, we can check what was the reason behind it with this CTE
    select
        archive_reason_id,
        reason_type,
        archive_reason_text

    from
        {{ ref('stg_ashby_deel__archive_reasons') }}
),

sources as ( -- Brings the sources of the candidates
    select
        s.source_id,
        s.source_title,
        a.source_type_title

    from
        {{ ref('stg_ashby_deel__sources') }} as s
        left join {{ ref('stg_ashby_deel__source_types') }} as a
            on s.source_type_id = a.source_type_id

),

openings as ( -- Brings information about the openings, the jobs a worker can apply to
    select
        o.opening_id,
        ov.identifier,
        o.opening_state

    from {{ ref('stg_ashby_deel__openings') }} as o
        left join {{ ref('stg_ashby_deel__openings_version') }} as ov
            on o.opening_id = ov.opening_id
    where ov.is_latest_version

),

openings_ids as (
    select distinct
        oa.application_id,
        oa.opening_id,
        o.identifier,
        o.opening_state
    from
        {{ ref('stg_ashby_deel__opening_applications') }} as oa
        left join openings as o
            on oa.opening_id = o.opening_id
    qualify row_number() over (partition by oa.application_id order by oa.opening_applications_type asc) = 1 -- if an application has both types hire and lock, just select the hire one
),

final as (
    select
        -- Primary Key
        ah.application_history_id,

        -- IDs
        ah.application_id,
        oi.opening_id,
        a.candidate_id,
        j_new.job_id,
        oi.identifier,

        -- Strings
        c.candidate_name,
        c.candidate_last_company,
        c.candidate_last_position,
        c.candidate_city_name,
        c.candidate_region_name,
        c.candidate_country_name,
        s.source_title,
        s.source_type_title,
        j_new.job_title,
        j_previous.job_title as previous_job_title,
        j_new.team_name,
        j_new.team_depth,
        j_new.level_1_team,
        j_new.level_2_team,
        j_new.level_3_team,
        j_new.level_4_team,
        j_new.level_5_team,
        j_new.level_6_team,
        j_new.team_route,
        j_new.team_top_level,
        j_new.employment_type,
        a.application_status,
        a.process_status,
        j_new.job_status,
        i_new.interview_stage_title,
        i_new.interview_stage_type,
        i_previous.interview_stage_title as previous_interview_stage_title,
        i_previous.interview_stage_type as previous_interview_stage_type,
        ar.reason_type as archive_reason_type,
        ar.archive_reason_text,
        oi.opening_state,

        -- Numerics
        ah.sequence_number,
        datediff(day, ah.entered_stage_at, ah.left_stage_at) as days_in_stage,
        datediff(
            day,
            min(ah.entered_stage_at) over (partition by ah.application_id),
            max(ah.entered_stage_at) over (partition by ah.application_id)
        ) as total_days_application,
        sc.avg_recommendation,

        -- Booleans
        ah.is_transfer,
        j_new.is_job_confidential,
        ah.new_job_id != ah.previous_job_id as has_job_changed,
        iff(j_previous.job_title != j_new.job_title, true, false) as has_job_title_changed,
        (ah.left_stage_at is null) as is_application_current_stage,

        -- Timestamps
        ah.entered_stage_at,
        ah.left_stage_at,
        a.application_created_at,
        ah.application_history_created_at,
        ah.application_history_updated_at

    from {{ ref('stg_ashby_deel__applications_history') }} as ah
        left join applications as a
            on ah.application_id = a.application_id
        left join candidates as c
            on a.candidate_id = c.candidate_id
        left join jobs as j_new
            on ah.new_job_id = j_new.job_id
        left join jobs as j_previous
            on ah.previous_job_id = j_previous.job_id
        left join interviews as i_new
            on ah.new_interview_stage_id = i_new.interview_stage_id
        left join interviews as i_previous
            on ah.previous_interview_stage_id = i_previous.interview_stage_id
        left join archive_reasons as ar
            on ah.archive_reason_id = ar.archive_reason_id
        left join sources as s
            on a.source_id = s.source_id
        left join scores as sc
            on ah.application_history_id = sc.application_history_id
        left join openings_ids as oi
            on ah.application_id = oi.application_id
)

select * from final
