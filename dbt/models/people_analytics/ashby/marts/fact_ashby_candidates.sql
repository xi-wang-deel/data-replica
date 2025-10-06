-- fact_ashby_candidates

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),  
    schema = 'recruiting',
    tags = ['people','ashby']
  )
}}

with candidates_info as ( -- The general info of the candidates
    select
        candidate_id,
        candidate_name,
        candidate_email_address,
        candidate_last_company,
        candidate_last_position,
        candidate_city_name,
        candidate_region_name,
        candidate_country_name,
        origin,
        source_title,
        source_type_title,
        has_open_applications,
        candidate_data_created_at,
        candidate_data_updated_at,
        added_at
    from {{ ref('int_ashby_candidates') }}
),

candidates_measures as ( -- The measures we want to have for each candidate
    select
        candidate_id,
        count(distinct application_id) as total_applications_count,
        count(distinct job_id) as total_applied_jobs_count,
        min(min(application_created_at)) over (partition by candidate_id) as first_overall_applied_date, -- using min(min(X)) over () syntax removes the need of having the field X in the select statement
        max(max(application_created_at)) over (partition by candidate_id) as last_overall_applied_date, -- using max(max(X)) over () syntax removes the need of having the field X in the select statement
        datediff(day, first_overall_applied_date, last_overall_applied_date) as overall_application_span_days,
        count(distinct team_name) as total_teams_applied_count,
        max(sequence_number) + 1 as max_stage_reached, -- sequence number starts at 0
        count(distinct source_title) as total_source_channels_count,
        sum(iff(is_transfer, 1, 0)) as total_transfer_application
    from {{ ref('int_ashby_applications_history') }}
    group by all

),

base_applications_measures as (
    select
        candidate_id,
        application_id,
        max_by(job_title, application_history_created_at) as last_app_applied_job_title,
        max_by(team_name, application_history_created_at) as last_app_applied_team_name,
        max_by(interview_stage_type, application_history_created_at) as max_stage_type_reached,
        round(avg(avg_recommendation), 2) as avg_recommendation,
        max(max(application_history_created_at)) over (partition by application_id) as max_application_history_created_at, -- using max(max(X)) over () syntax removes the need of having the field X in the select statement
        regexp_count(lower(listagg(archive_reason_type, ' / ')), 'rejected_by_org') as times_deel_rejected, -- it needed to be counted because the candidate can be rejected more than once per application
        regexp_count(lower(listagg(archive_reason_type, ' / ')), 'rejected_by_candidate') as times_candidate_withdrew,
        regexp_count(lower(listagg(archive_reason_type, ' / ')), 'other') as times_archived_other_reason,
        regexp_count(lower(listagg(interview_stage_type, ' / ')), 'offer') as times_offer_made,
        regexp_count(lower(listagg(interview_stage_type, ' / ')), 'hired') as times_hired, -- the candidate can be "hired" multiple times with the same application, e.g., in transfer cases
        count(distinct case when lower(interview_stage_type) = 'hired' then candidate_id end) as candidates_hired, -- the candidate can be "hired" multiple times with the same application, e.g., in transfer cases

        /* the use of the max is necessary to handle null values for the same application, as we only have 1 interview stage type as 'hired' per application,
         all the other stage types will have null values, thus producing more than 1 row per same application id */
        max(iff(lower(interview_stage_type) = 'hired', total_days_application, null)) as days_to_hire,
        max(iff(lower(interview_stage_type) = 'hired', job_title, null)) as hired_job_title,
        max(iff(lower(interview_stage_type) = 'hired', team_name, null)) as hired_team_name
    from {{ ref('int_ashby_applications_history') }}
    group by all
),

/* This CTE is necessary because we need to get the last hired job.
    A worker could be hired, then apply for another job within Deel and doesn't succeed, thus making their last applied job
    different from their last hired job. It is necessary the use of a new CTE because of the first_value window function
    that will not allow us to get its value from the same CTE above, due to grouping issues */

applications_with_last_hired_job as (
    select
        *,
        first_value(hired_job_title) ignore nulls over (partition by candidate_id order by max_application_history_created_at desc) as last_hired_job_title, -- we need to ignore nulls, because the last application doesn't mean necessarily the last HIRED job
        first_value(hired_team_name) ignore nulls over (partition by candidate_id order by max_application_history_created_at desc) as last_hired_team_name, -- we need to ignore nulls, because the last application doesn't mean necessarily the last HIRED job
        first_value(days_to_hire) ignore nulls over (partition by candidate_id order by max_application_history_created_at desc) as last_days_to_hire -- we need to ignore nulls, because the last application doesn't mean necessarily the last HIRED job
    from base_applications_measures
),

candidate_applications_measures as (

    select
        candidate_id,
        max_by(last_app_applied_job_title, max_application_history_created_at) as last_applied_job_title,
        max_by(last_app_applied_team_name, max_application_history_created_at) as last_applied_team_name,
        max(avg_recommendation) as max_avg_recommendation,
        min(avg_recommendation) as min_avg_recommendation,
        max_by(avg_recommendation, max_application_history_created_at) as last_avg_recommendation,
        last_days_to_hire,
        last_hired_job_title,
        last_hired_team_name,
        max_stage_type_reached,
        candidates_hired,
        sum(times_deel_rejected) as times_deel_rejected,
        sum(times_candidate_withdrew) as times_candidate_withdrew,
        sum(times_candidate_withdrew) as times_archived_other_reason,
        sum(times_offer_made) as times_offer_made,
        sum(times_hired) as times_hired,
        last_applied_job_title = last_hired_job_title as is_last_applied_job_matching_hired

    from applications_with_last_hired_job
    group by all
),

team_mapping as (
    select distinct
        team_name,
        hc_planning_group
    from {{ ref('int_ashby_teams') }}
),

deelers_info as (
    select
        personal_email,
        worker_id,
        manager_preferred_name,
        preferred_name,
        worker_status as deeler_status,
        residence_country,
        tenure_days
    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

final as (
    select
        ci.candidate_id,
        di.worker_id,


        ci.candidate_name,
        ci.candidate_email_address,
        ci.candidate_last_company,
        ci.candidate_last_position,
        ci.candidate_city_name,
        ci.candidate_region_name,
        ci.candidate_country_name,
        ci.origin,
        ci.source_title,
        ci.source_type_title,
        cam.last_applied_job_title,
        cam.last_applied_team_name,
        coalesce(tm_applied.hc_planning_group, cam.last_applied_team_name) as last_applied_hc_planning_group,
        cam.last_hired_job_title,
        cam.last_hired_team_name,
        coalesce(tm_hired.hc_planning_group, cam.last_hired_team_name) as last_hired_hc_planning_group,
        di.preferred_name,
        di.manager_preferred_name,
        di.residence_country as deeler_residence_country,
        di.deeler_status,
        di.tenure_days,

        cm.total_applications_count,
        cm.total_applied_jobs_count,
        cm.total_teams_applied_count,
        cm.total_source_channels_count,
        cm.overall_application_span_days,
        cm.max_stage_reached,
        cam.max_stage_type_reached,
        cam.candidates_hired,
        cm.total_transfer_application,
        cam.min_avg_recommendation,
        cam.max_avg_recommendation,
        cam.last_avg_recommendation,
        cam.last_days_to_hire,
        cam.times_deel_rejected,
        cam.times_candidate_withdrew,
        cam.times_archived_other_reason,
        cam.times_offer_made,
        cam.times_hired,

        iff(cm.total_applications_count is null, false, true) as has_candidate_applied,
        iff(cam.times_hired > 0, true, false) as was_hired,
        case
            when di.personal_email is not null and was_hired then true
            when di.personal_email is null and was_hired then false
        end as is_deel_record_found,
        ci.has_open_applications,
        cam.is_last_applied_job_matching_hired,

        cm.first_overall_applied_date,
        cm.last_overall_applied_date,
        ci.candidate_data_created_at,
        ci.candidate_data_updated_at,
        ci.added_at

    from candidates_info as ci
        left join candidate_applications_measures as cam
            on ci.candidate_id = cam.candidate_id
        left join candidates_measures as cm
            on ci.candidate_id = cm.candidate_id
        left join deelers_info as di
            on
                ci.candidate_email_address = di.personal_email
                or lower(di.preferred_name) = lower(ci.candidate_name)
        left join team_mapping as tm_applied
            on cam.last_applied_team_name = tm_applied.team_name
        left join team_mapping as tm_hired
            on cam.last_hired_team_name = tm_hired.team_name

)

select * from final
