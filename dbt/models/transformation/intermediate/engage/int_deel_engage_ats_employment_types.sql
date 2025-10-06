-- int_deel_engage_ats_employment_types

{{ config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
) }}

select
    je.job_employment_type_id,
    je.job_id,
    je.organization_id,
    je.employment_type_id,
    je.created_at as job_employment_type_created_at,
    e.name,
    e.created_at as employment_type_created_at
from {{ ref('stg_deel_ats__job_employment_types') }} as je
    left join {{ ref('stg_deel_ats__employment_types') }} as e
        on je.employment_type_id = e.employment_type_id
