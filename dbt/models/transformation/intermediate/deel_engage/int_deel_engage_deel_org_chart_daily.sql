-- int_deel_engage_deel_org_chart_daily.sql

{{
  config(
    materialized = 'incremental',
    on_schema_change='append_new_columns',
    full_refresh = false,
    schema = 'deel_engage',
    tags = ['daily']
  )
}}

with deel_profiles as (
    select
        p.engage_org_profile_id,
        p.slack_user_id,
        u.email as deel_work_email,
        p.reports_to_id,
        p.first_name || ' ' || p.last_name as name,
        p.job_title,
        cd.name as department
    from
        {{ ref('stg_roots_engage_org__profile') }} as p
        left join {{ ref('stg_roots_engage_org__user') }} as u
            on u.engage_org_user_id = p.user_id
        left join {{ ref('stg_roots_engage_org__company_department') }} as cd
            on p.department_id = cd.engage_org_department_id
    where p.company_id = '9c944a1b-d86c-4b8f-921a-ee0ebe5525ff' --and p.is_authorized = true
    qualify row_number() over (partition by p.external_id order by p.created_at desc) = 1
),

final as (
    select
        f.engage_org_profile_id,
        f.slack_user_id,
        f2.engage_org_profile_id as manager_engage_org_profile_id,
        f.deel_work_email,
        f.name,
        f.job_title,
        f.department,
        f2.deel_work_email as manager_deel_work_email,
        f2.name as manager_name,
        f2.job_title as manager_job_title,
        f2.department as manager_department,
        'direct_manager' as work_relationship,
        current_date as inserted_date
    from
        deel_profiles as f
        left join deel_profiles as f2
            on f.reports_to_id = f2.engage_org_profile_id
    where
        f.reports_to_id is not null
        and f.deel_work_email is not null
)

select
    {{ dbt_utils.generate_surrogate_key(['engage_org_profile_id', 'inserted_date']) }} as unique_key,
    *
from final
{% if is_incremental() %}
  where inserted_date > (select max(inserted_date) from {{ this }}) -- add this condition to avoid duplicates on consecutive runs for the daily DAG
{% endif %}
