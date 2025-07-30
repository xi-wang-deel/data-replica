-- deel_fact_time_off_approvals.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'deel_pto',
    tags = ['people'],
    )
}}

with deelers_info as (
    select
        deel_people_id,
        worker_id,
        preferred_name,
        is_manager

    from {{ ref('dim_deel_employees_hris_cleaned') }}
),

final as (
    select
        s.time_off_approval_id,
        s.time_off_id,
        di.worker_id as reviewer_worker_id,
        di.preferred_name as reviewer_preferred_name,
        di.is_manager as is_reviewer_manager,
        s.approval_status,
        s.approval_comment,
        s.approved_at,
        s.updated_at,
        s.created_at

    from {{ source('ddd_time_off', 'fact_time_off_approvals_source') }} as s
        left join deelers_info as di
            on s.reviewer_deel_people_id = di.deel_people_id
    where s.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
)

select *
from final
