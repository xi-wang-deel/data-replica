-- stg_deel_public__worker_document_requirements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        --IDs
        id as worker_document_requirement_id,
        organization_id,
        file_id,
        template_id,
        creator_id,

        -- Strings
        name,
        description,
        hiring_types,
        action_required,
        document_type,
        submission_type,
        ip,
        client_signature,
        who_should_sign_document,
        deel_template_type,

        -- Numerics
        expected_quantity_of_files,

        -- Booeleans
        is_required,
        is_client_signature_required,

        -- Dates

        -- Timestamps
        required_since,
        disabled_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'worker_document_requirements') }}
    where _fivetran_deleted = false
)

select *
from final
