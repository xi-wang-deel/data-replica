-- deel_mobility_work_authorization_verifications.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}


with hours_to_complete_prep as (
    select
        id,
        status,
        dbt_valid_from,
        dbt_valid_to,
        timestampdiff(hour,
            first_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc),
            last_value(dbt_valid_from) over (partition by id order by dbt_valid_from asc)
        ) as hours_to_process_wav
    from {{ ref('deel_mobility__work_authorization_verifications_snapshot') }}
),

hours_to_complete_final as (
    select
        id,
        max(dbt_valid_from) as wav_decision_date,
        max(hours_to_process_wav) as hours_to_process_wav
    from hours_to_complete_prep
    where
        hours_to_process_wav not in ('113', '0')
        and status in ('APPROVED', 'REJECTED')
    group by 1
),

final as (
    select
        wav.id,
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
        wav.status,
        htcf.hours_to_process_wav,
        htcf.wav_decision_date,
        wav.created_at,
        wav.updated_at
    from
        {{ ref("stg_deel_mobility__work_authorization_verifications") }} as wav
        left join hours_to_complete_final as htcf
            on htcf.id = wav.id
        left join {{ ref("stg_deel_mobility__visa_applicants") }} as ap
            on ap.id = wav.applicant_id
        left join {{ ref("stg_deel_mobility__companies") }} as c
            on c.company_id = wav.company_id
        left join {{ ref("stg_deel_mobility__agents") }} as a
            on a.agent_id = wav.agent_id
        left join {{ ref("stg_deel_mobility__profiles") }} as pa
            on pa.id = ap.profile_id
        left join {{ ref("stg_deel_mobility__profiles") }} as csm
            on csm.id = wav.customer_success_id
        left join {{ ref("stg_deel_mobility__profiles") }} as ee
            on ee.id = wav.employee_experience_id
)

select distinct *
from final
