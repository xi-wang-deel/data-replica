-- int_deel_compensation_job_architectures

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with job_architectures as (
    select *
    from {{ ref('stg_compensation_management_public_stream__job_families') }}
),

organizations as (
    select *
    from {{ ref('stg_compensation_management_public_stream__organizations') }}
    where {{ filter_out_test_org_id('deel_organization_id') }}
),

csv_job_architecture_uploads as (
    select
        etl_job_id as csv_upload_id,
        creator_id,
        status,
        preset,
        headers:"Job Family":"sample"::string as job_family_name,
        created_at,
        error
    from {{ ref('stg_deel_public__etl_jobs') }}
    where preset in ('update_job_architecture', 'create_job_architecture')
),

bridge_csv_to_orgs as (

    select
        csv.*,
        p.organization_id
    from csv_job_architecture_uploads as csv
        inner join {{ ref('int_organization_profiles') }} as p on
            csv.creator_id = p.profile_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organizations.deel_organization_id', 'job_architectures.id', 'csv.csv_upload_id']) }} as unique_key,
        organizations.deel_organization_id as organization_id,
        job_architectures.id as job_architecture_id,
        job_architectures.name as job_architecture_name,
        csv.csv_upload_id,
        csv.preset as csv_upload_action,
        csv.status as csv_upload_status,
        iff(csv.status = 'STORED', true, false) as is_csv_upload_successful,

        -- timestamps
        csv.created_at as csv_upload_created_at,
        job_architectures.created_at as job_architecture_created_at,
        job_architectures.updated_at as job_architecture_updated_at

    from job_architectures
        inner join organizations on job_architectures.organization_id = organizations.id
        left join bridge_csv_to_orgs as csv on
            organizations.deel_organization_id = csv.organization_id
            and job_architectures.name = csv.job_family_name
)

select *
from final
