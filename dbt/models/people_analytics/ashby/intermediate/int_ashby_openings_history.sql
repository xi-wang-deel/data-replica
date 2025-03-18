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
        max(case when custom_field_title = 'PRM / PIM Country' then field_value end) as prm_pim_country,
        max(case when custom_field_title = 'Standardized Job Title' then field_value end) as standardized_job_title,
        max(case when custom_field_title = 'Head of Department' then field_value end) as department_head,
        max(case when custom_field_title = 'Sales Region' then field_value end) as sales_region,
        max(case when custom_field_title = 'Sales - Sub Region' then field_value end) as sales_sub_region,
        max(case when custom_field_title = 'Sales - Segment' then field_value end) as sales_segment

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
        concat(first_name, ' ', last_name) as author_name,
        global_role as author_global_role
    from {{ ref('stg_ashby_deel__app_users') }}
)

select
    oh.opening_history_id,
    oh.opening_id,
    oh.state_changed_by_user_id,
    o.author_id,

    au.author_name,
    au.author_global_role,
    au_state.author_name as state_changed_by,
    au_state.author_global_role as state_changed_by_global_role,
    o.opening_state as opening_last_state,
    oh.opening_state,
    o.close_reason_text,
    oa.reason_type,
    oa.archive_reason_text,
    oa.org_location_name,

    o.is_archived,
    o.archived_at,
    row_number() over (partition by oh.opening_id order by oh.opening_history_created_at asc, oh.opening_history_updated_at asc) as sequence_number,

    o.opening_created_at,
    o.opening_updated_at,
    o.opened_at,
    o.closed_at,
    oh.opening_history_created_at,
    oh.opening_history_updated_at,
    oh.state_changed_at as entered_state_at,
    lead(oh.state_changed_at)
        over (partition by oh.opening_id order by oh.opening_history_created_at asc, oh.opening_history_updated_at asc)
        as exited_state_at

from base as oh
    left join openings as o
        on oh.opening_id = o.opening_id
    left join ashby_users as au
        on o.author_id = au.app_user_id
    left join ashby_users as au_state
        on oh.state_changed_by_user_id = au_state.app_user_id
    left join openings_applications as oa
        on o.opening_id = oa.opening_id
