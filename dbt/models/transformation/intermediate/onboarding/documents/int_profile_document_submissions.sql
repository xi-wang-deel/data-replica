-- int_profile_document_submissions.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = 'profile_document_submissions_id',
    tags = ['daily', 'product']
  )
}}

with eor_files as (
    select
        'eor' as profile_type,
        eor_files.profile_id as profile_id,
        eor_files.submission_id as file_id,
        eor_files.created_at as file_created_at,
        profile.created_at as profile_created_at
    from {{ ref('stg_deel_public__profile') }} as profile
        inner join {{ ref('stg_deel_public__eor_employee_file_submission') }} as eor_files
            on profile.profile_id = eor_files.profile_id
),

contractor_files as (
    select
        profile.profile_type as profile_type,
        contractor_files.profile_id as profile_id,
        contractor_files.file_id as file_id,
        contractor_files.created_at as file_created_at,
        profile.created_at as profile_created_at
    from {{ ref('stg_deel_public__profile') }} as profile
        inner join {{ ref('stg_deel_public__contractor_files') }} as contractor_files
            on profile.profile_id = contractor_files.profile_id
    where profile.profile_type in ('contractor', 'direct_employee')
),

client_files as (
    select
        'client' as profile_type,
        client_files.submitted_by_profile_id as profile_id,
        client_files.legal_entity_document_submissions_id as file_id,
        client_files.created_at as file_created_at,
        profile.created_at as profile_created_at
    from {{ ref('stg_deel_public__profile') }} as profile
        inner join {{ ref('stg_deel_public__legal_entity_document_submissions') }} as client_files
            on profile.profile_id = client_files.submitted_by_profile_id
),

union_cte as (
    select * from eor_files
    union all
    select * from contractor_files
    union all
    select * from client_files
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['union_cte.profile_id', 'union_cte.file_id']) }} as profile_document_submissions_id,
        union_cte.profile_id,
        union_cte.file_id,
        union_cte.file_created_at,
        union_cte.profile_created_at,
        union_cte.profile_type,
        -- For custom documents, select the latest date between the custom document creation date and the profile creation date.
        -- This ensures that if the profile was created before the custom document, the custom document's creation date is used
        iff(worker_document_requirements.worker_document_requirement_id is null, 'compliance', 'custom') as file_type,
        case
            -- if the file is not present in worker_document_requirements, then the file is a custom file
            when iff(worker_document_requirements.worker_document_requirement_id is null, 'compliance', 'custom') = 'custom'
                then greatest(union_cte.file_created_at, union_cte.profile_created_at)
            else union_cte.profile_created_at
        end as requested_at
    from union_cte
        left join {{ ref('worker_document_requirements') }} as worker_document_requirements
            on union_cte.file_id = worker_document_requirements.file_id
)

select * from final
