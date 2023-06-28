-- stg_deel_public__worker_document_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as worker_document_requirement_id,
        organization_id,
        name,
        description,
        created_at,
        disabled_at,
        hiring_types,
        expected_quantity_of_files,
        is_required,
        template_file_id,
        required_since,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'worker_document_requirements') }}
)

select *
from final
