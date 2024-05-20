-- deel_mobility_visa_applicants.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with documents as (
    select *
    from
        {{ ref('stg_deel_mobility__visa_applicant_documents') }}
    qualify
        row_number() over(partition by applicant_id order by created_at desc nulls last) = 1
),

final as (
    select
        va.id,
        p.profile_id,
        stg_c.contract_id,
        p.first_name,
        p.last_name,
        p.type,
        va.highest_education_level,
        va.residence_country,
        va.nationality,
        va.linked_in_url,
        va.citizenship,
        va.dependents,
        va.birth_date,
        va.created_at,
        va.updated_at
    from
        {{ ref('stg_deel_mobility__visa_applicants') }} as va
        left join {{ ref('stg_deel_mobility__profiles') }} as p
            on p.id = va.profile_id
        left join documents vad
            on va.id = vad.applicant_id
        left join {{ ref('stg_deel_mobility__contracts') }} as cs
            on vad.contract_id = cs.id
        left join {{ ref('stg_deel_public__contract') }} as stg_c
            on stg_c.contract_oid = cs.contract_oid
)

select *
from final
