-- int_ashby_openings_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'int_recruiting',
    tags = ['people','ashby']
  )
}}

with cleaned_custom_fields as ( -- Base for the Custom fields, already filtered on the Opening Version type, and where they are still valid
    select
        custom_field_id,
        custom_field_title,
        field_type
    from {{ ref('stg_ashby_deel__custom_fields') }}
    where
        object_type = 'opening_version'
        and deactivated_at is null

),

expanded_table as ( -- CTE to expand the custom fields json and join it with the base table
    select
        oh.opening_history_id,
        oh.opening_id,
        oh.state_changed_by_user_id,
        oh.new_state as opening_state,
        oh.opening_history_created_at,
        oh.opening_history_updated_at,
        oh.state_changed_at,
        cf.custom_field_id,
        cf.custom_field_title,
        cf.field_type,
        case
            when
                cf.field_type = 'Currency'
                then json_fields[cf.custom_field_id]:value::string || ' ' || json_fields[cf.custom_field_id]:currencyCode::string --noqa
            when cf.field_type in ('String', 'ValueSelect', 'Date', 'LongText') then json_fields[cf.custom_field_id]::string --noqa
            when cf.field_type = 'Boolean' then json_fields[cf.custom_field_id]::boolean::string --noqa
            when cf.field_type = 'Number' then json_fields[cf.custom_field_id]::number::string --noqa
            when cf.field_type = 'MultiValueSelect' then json_fields[cf.custom_field_id]::string --noqa
            else json_fields[cf.custom_field_id]::string --noqa
        end as field_value
    from {{ ref('stg_ashby_deel__openings_history') }} as oh
        left join {{ ref('stg_ashby_deel__openings_version') }} as ov
            on oh.opening_id = ov.opening_id
        cross join cleaned_custom_fields as cf,
        lateral (select parse_json(ov.custom_fields) as json_fields)

    where json_fields[cf.custom_field_id] is not null --noqa
),

base as ( -- Linking each custom field to it's own column
    select
        opening_history_id,
        opening_id,
        state_changed_by_user_id,
        opening_state,
        opening_history_created_at,
        opening_history_updated_at,
        state_changed_at,
        max(case when custom_field_title = 'PRM and PIM Job Family' then field_value end) as prm_pim_family,
        max(case when custom_field_title = 'Change History + Notes' then field_value end) as change_history,
        max(case when custom_field_title = 'Is Backfill?' then field_value end) as is_backfill,
        max(case when custom_field_title = 'Target Hire Month' then field_value end) as target_hire_month,
        max(case when custom_field_title = 'Finance Department' then field_value end) as finance_department,
        max(case when custom_field_title = 'Sales - Product Line' then field_value end) as sales_product_line,
        max(case when custom_field_title = 'Standardized Job Title' then field_value end) as standardized_job_title,
        max(case when custom_field_title = 'Head of Department' then field_value end) as department_head,
        max(case when custom_field_title = 'Sales Region' then field_value end) as sales_region,
        max(case when custom_field_title = 'Sales - Sub Region' then field_value end) as sales_sub_region,
        max(case when custom_field_title = 'Sales - Segment' then field_value end) as sales_segment,
        max(case when trim(custom_field_title) = 'HC Type' then field_value end) as hc_type,
        max(case when trim(custom_field_title) = 'Country Tier' then field_value end) as country_tier,
        max(case when trim(custom_field_title) = 'Org' then field_value end) as org,
        max(case when trim(custom_field_title) = 'Director' then field_value end) as director,
        max(case when trim(custom_field_title) = 'Compensation Range' then field_value end) as compensation_range,
        max(case when trim(custom_field_title) = 'Employment Type' then field_value end) as employment_type,
        max(case when trim(custom_field_title) = 'Target Start Date' then field_value end) as cf_target_start_date,
        max(case when trim(custom_field_title) = 'Sales - Sales Lead' then field_value end) as sales_lead,
        max(case when trim(custom_field_title) = 'Entity' then field_value end) as entity,
        max(case when trim(custom_field_title) = 'Target Hire Date' then field_value end) as custom_field_target_hire_date,
        max(case when trim(custom_field_title) = 'Deel Job Profile' then field_value end) as deel_job_profile,
        max(case when trim(custom_field_title) = 'Sales Job Profile' then field_value end) as sales_job_profile,
        max(case when trim(custom_field_title) = 'Change Date' then field_value end) as change_date,
        max(case when trim(custom_field_title) = 'Audit Test' then field_value end) as audit_test,
        max(case when trim(custom_field_title) = 'Employment Type (FTE/IC)' then field_value end) as employment_type_fte_ic,
        max(case when trim(custom_field_title) = 'Priority' then field_value end) as priority,
        max(case when trim(custom_field_title) = 'Approved by' then field_value end) as approved_by,
        max(case when trim(custom_field_title) = 'PRM / PIM Country' then field_value end) as prm_pim_country,
        max(case when trim(custom_field_title) = 'Sub-team' then field_value end) as sub_team,
        max(case when trim(custom_field_title) = 'Job Seniority Level' then field_value end) as job_seniority_level,
        max(case when trim(custom_field_title) = 'Sales - Sales Team' then field_value end) as sales_team,
        max(case when trim(custom_field_title) = 'Hiring Manager' then field_value end) as cf_hiring_manager,
        max(case when custom_field_title = 'Backfill team member name' then field_value end) as backfill_name

    from expanded_table
    group by all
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
        ar.archive_reason_text
    from {{ ref('stg_ashby_deel__opening_applications') }} as oa
        left join {{ ref('stg_ashby_deel__applications') }} as a
            on oa.application_id = a.application_id
        left join {{ ref('stg_ashby_deel__archive_reasons') }} as ar
            on a.archive_reason_id = ar.archive_reason_id
        left join {{ ref('int_ashby_jobs') }} as j
            on a.job_id = j.job_id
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
