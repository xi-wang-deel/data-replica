-- deel_mobility_visa_immigration_assessments.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with hours_to_complete_via as (
    select
        id,
        status,
        dbt_valid_from,
        dbt_valid_to,
        timestampdiff(hour,
            first_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc),
            last_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc)
        ) as hours_to_process_via
    from {{ ref('deel_mobility__visa_immigration_assessments_snapshot') }}
    where deleted_at is null
),

hours_to_complete_final as (
    select
        id,
        max(dbt_valid_from) as via_decision_date,
        max(hours_to_process_via) as hours_to_process_via
    from hours_to_complete_via
    where
        hours_to_process_via != 0
        and status in ('DONE', 'INELIGIBLE')
    group by 1
),

final as (
    select
        via.id,
        pa.profile_id as applicant_profile_id,
        c.organization_id,
        a.profile_id as agent_profile_id,
        ee.profile_id as employee_experience_profile_id,
        csm.profile_id as customer_success_profile_id,
        pa.full_name as applicant_full_name,
        pa.type as applicant_profile_type,
        ap.residence_country as applicant_residence_country,
        ap.nationality as applicant_nationality,
        c.company_name,
        via.status,
        via.note,
        htcf.hours_to_process_via,
        htcf.via_decision_date,
        via.created_at,
        via.updated_at
    from
        {{ ref("stg_deel_mobility__visa_immigration_assessments") }} as via
        left join hours_to_complete_final as htcf
            on htcf.id = via.id
        left join {{ ref("stg_deel_mobility__visa_applicants") }} as ap
            on ap.id = via.applicant_id
        left join {{ ref("stg_deel_mobility__companies") }} as c
            on c.company_id = via.company_id
        left join {{ ref("stg_deel_mobility__agents") }} as a
            on a.agent_id = via.agent_id
        left join {{ ref("stg_deel_mobility__profiles") }} as pa
            on pa.id = ap.profile_id
        left join {{ ref("stg_deel_mobility__profiles") }} as csm
            on csm.id = via.customer_success_id
        left join {{ ref("stg_deel_mobility__profiles") }} as ee
            on ee.id = via.employee_experience_id
)

select *
from final
