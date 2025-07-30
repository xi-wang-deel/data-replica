-- int_ashby_openings_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with custom_fields_base as ( -- Base for the Custom fields, already filtered on the Opening Version type, and where they are still valid
    select *
    from {{ ref('int_ashby_openings_custom_fields') }}
),

base as ( -- Linking each custom field to it's own column
    select
        oh.opening_history_id,
        oh.opening_id,
        oh.state_changed_by_user_id,
        oh.new_state as opening_state,
        oh.opening_history_created_at,
        oh.opening_history_updated_at,
        oh.state_changed_at,
        c.* exclude opening_id

    from {{ ref('stg_ashby_deel__openings_history') }} as oh
        left join custom_fields_base as c
            on oh.opening_id = c.opening_id
),

openings as ( -- Brings information about the openings, the jobs a worker can apply to
    select

        o.opening_id,
        o.close_reason_id,
        o.author_id,
        cjr.reason_text as close_reason_text,
        o.opening_state,
        o.import_source,
        o.is_archived,
        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        o.archived_at
    from {{ ref('stg_ashby_deel__openings') }} as o
        left join {{ ref('stg_ashby_deel__close_job_reasons') }} as cjr
            on o.close_reason_id = cjr.close_job_reason_id
),

openings_applications as (
    select
        a.job_id,
        oa.opening_id,
        oa.application_id,
        j.org_location_name,
        ar.reason_type,
        ar.archive_reason_text,
        j.is_confidential as is_job_confidential
    from {{ ref('stg_ashby_deel__opening_applications') }} as oa
        left join {{ ref('stg_ashby_deel__applications') }} as a
            on oa.application_id = a.application_id
        left join {{ ref('stg_ashby_deel__archive_reasons') }} as ar
            on a.archive_reason_id = ar.archive_reason_id
        left join {{ ref('int_ashby_jobs') }} as j
            on a.job_id = j.job_id
    qualify row_number() over (partition by oa.opening_id order by oa.opening_applications_updated_at desc) = 1
),

ashby_users as ( -- Information about the Ashby Users (Deelers)
    select
        app_user_id,
        concat(first_name, ' ', last_name) as user_name,
        global_role as author_global_role
    from {{ ref('stg_ashby_deel__app_users') }}
),

job_user_id as ( -- Gets the name of the Deeler responsible for each role in the hiring process
    select
        jur.job_id,
        max(case when p.process_role_type_title = 'Hiring Manager' then au.user_name end) as hiring_manager,
        max(case when p.process_role_type_title = 'Recruiter' then au.user_name end) as recruiter,
        max(case when p.process_role_type_title = 'Sourcer' then au.user_name end) as sourcer,
        max(case when p.process_role_type_title = 'Recruiting Coordinator' then au.user_name end) as recruiting_coordinator

    from {{ ref('stg_ashby_deel__job_user_roles') }} as jur
        left join {{ ref('stg_ashby_deel__process_role_types') }} as p
            on jur.process_role_type_id = p.process_role_type_id
        left join ashby_users as au
            on jur.user_id = au.app_user_id
    group by all
),

final as (
    select
        oh.opening_history_id,
        oh.opening_id,
        oh.state_changed_by_user_id,
        o.author_id,
        oa.job_id,

        au.user_name as author_name,
        au.author_global_role,
        au_state.user_name as state_changed_by,
        au_state.author_global_role as state_changed_by_global_role,
        o.opening_state as opening_last_state,
        oh.opening_state,
        o.close_reason_text,
        oa.reason_type,
        oa.archive_reason_text,
        oa.org_location_name,

        o.is_archived,
        oa.is_job_confidential,
        o.archived_at,
        row_number() over (
            partition by
                oh.opening_id order by
                oh.opening_history_created_at asc,
                oh.opening_history_updated_at asc
        ) as sequence_number,

        o.opening_created_at,
        o.opening_updated_at,
        o.opened_at,
        o.closed_at,
        oh.opening_history_created_at,
        oh.opening_history_updated_at,
        oh.state_changed_at as entered_state_at,
        lead(oh.state_changed_at)
            over (partition by oh.opening_id order by oh.opening_history_created_at asc, oh.opening_history_updated_at asc)
            as exited_state_at,
        oh.prm_pim_family,
        oh.change_history,
        oh.is_backfill,
        oh.target_hire_month,
        oh.finance_department,
        oh.sales_product_line,
        oh.standardized_job_title,
        oh.department_head,
        oh.sales_region,
        oh.sales_sub_region,
        oh.sales_segment,
        oh.hc_type,
        oh.country_tier,
        oh.org,
        oh.director,
        oh.compensation_range,
        oh.employment_type,
        oh.cf_target_start_date,
        oh.sales_lead,
        oh.entity,
        oh.custom_field_target_hire_date,
        oh.deel_job_profile,
        oh.sales_job_profile,
        oh.change_date,
        oh.audit_test,
        oh.employment_type_fte_ic,
        oh.priority,
        oh.approved_by,
        oh.prm_pim_country,
        oh.sub_team,
        oh.job_seniority_level,
        oh.sales_team,
        oh.cf_hiring_manager,
        oh.backfill_name,


        jui.hiring_manager,
        jui.recruiter,
        jui.sourcer,
        jui.recruiting_coordinator

    from base as oh
        left join openings as o
            on oh.opening_id = o.opening_id
        left join ashby_users as au
            on o.author_id = au.app_user_id
        left join ashby_users as au_state
            on oh.state_changed_by_user_id = au_state.app_user_id
        left join openings_applications as oa
            on o.opening_id = oa.opening_id
        left join job_user_id as jui
            on oa.job_id = jui.job_id
)

select * from final
qualify row_number() over (partition by opening_history_id order by opening_created_at desc) = 1
