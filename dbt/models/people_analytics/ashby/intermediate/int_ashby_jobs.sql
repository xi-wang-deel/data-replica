-- int_ashby_jobs.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with teams as ( -- Brings information about the teams a job is registered
    select
        t.team_id,
        t.team_name,
        pt.team_name as parent_team_name,
        t.is_archived

    from
        {{ ref('stg_ashby_deel__teams') }} as t
        left join {{ ref('stg_ashby_deel__teams') }} as pt
            on t.parent_team_id = pt.team_id

),

locations as ( -- This CTE brings information about locations related to Deel
    select
        org_location_id,
        org_location_name as job_location
    from {{ ref('stg_ashby_deel__org_locations') }}
),

process_role_types as (
    select
        process_role_type_id,
        process_role_type_title -- e.g. "Recruiter" or "Hiring Manager"
    from {{ ref('stg_ashby_deel__process_role_types') }}
),

-- ashby_users as ( -- This CTE brings information about the users of Ashby (Deelers)
--     select
--         jur.job_id,
--         jur.user_id,
--         prt.process_role_type_title as deeler_hiring_role,
--         au.email,
--         concat(au.first_name, ' ', au.last_name) as full_name,
--         au.global_role
--     from {{ ref('stg_ashby_deel__job_user_roles') }} as jur
--         inner join process_role_types as prt
--             on jur.process_role_type_id = prt.process_role_type_id
--         left join {{ ref('stg_ashby_deel__app_users') }} as au
--             on jur.user_id = au.app_user_id
-- ),

authors as (
    select
        app_user_id,
        concat(first_name, ' ', last_name) as author_name,
        global_role as author_global_role
    from {{ ref('stg_ashby_deel__app_users') }}
),

close_job_reasons as ( -- The reasons why a job was closed
    select
        close_job_reason_id,
        reason_text as close_reason_text
    from {{ ref('stg_ashby_deel__close_job_reasons') }}
),

applications as ( -- Each application has a job linked to it. People apply for jobs
    select
        job_id,
        max(application_created_at) as last_application_created_at,
        count(distinct candidate_id) as total_number_of_candidates,
        count(case when application_status = 'active' then 1 end) as number_of_active_candidates
    from {{ ref('stg_ashby_deel__applications') }}
    group by all
),

final as (
    select
        -- IDs
        -- {{ dbt_utils.generate_surrogate_key(['j.job_id', 'au.user_id', 'au.deeler_hiring_role']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['j.job_id']) }} as unique_key,
        j.job_id,
        -- au.user_id as job_user_id,
        j.author_id,

        -- Strings
        j.job_title,
        t.team_name,
        t.parent_team_name,
        aut.author_name,
        aut.author_global_role,
        -- au.deeler_hiring_role,
        -- au.full_name as deeler_name,
        -- au.email as deeler_email,
        j.job_status,
        j.employment_type,
        l.job_location,
        cjr.close_reason_text,

        -- Numerics
        a.total_number_of_candidates,
        a.number_of_active_candidates,
        case
            when j.job_status = 'closed' then datediff(day, j.opened_at, j.closed_at)
        end as days_until_closed,
        case
            when j.job_status = 'open' then datediff(day, j.opened_at, current_date)
        end as days_job_is_open,
        case
            when j.job_status = 'archived' then datediff(day, coalesce(j.opened_at, j.job_created_at), coalesce(j.closed_at, j.job_updated_at))
        end as days_until_archived,

        -- Booleans
        j.is_confidential,
        iff(j.opened_at is not null, true, false) as was_job_opened,
        case
            when contains(lower(cjr.close_reason_text), 'hired') then true
            when lower(j.job_status) = 'open' then false
            when cjr.close_reason_text is null then null
            else false
        end as was_job_filled,

        -- Timestamps
        j.job_created_at,
        j.job_updated_at,
        j.closed_at,
        j.opened_at,
        a.last_application_created_at

    from {{ ref('stg_ashby_deel__jobs') }} as j
        left join teams as t
            on j.team_id = t.team_id
        left join authors as aut
            on j.author_id = aut.app_user_id
        -- left join ashby_users as au
        --     on j.job_id = au.job_id
        left join locations as l
            on j.location_id = l.org_location_id
        left join close_job_reasons as cjr
            on j.close_job_reason_id = cjr.close_job_reason_id
        left join applications as a
            on j.job_id = a.job_id
)

select * from final
