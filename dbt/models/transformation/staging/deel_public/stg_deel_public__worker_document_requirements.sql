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

        --IDs
        id as worker_document_requirement_id,
        organization_id,
        file_id,
        template_id,
        creator_id,

        -- Strings
        null::varchar as name,
        null::varchar as description,
        {{ fivetran_estuary_variant_mapping('hiring_types') }} as hiring_types,
        action_required,
        document_type,
        submission_type,
        ip,
        null::varchar as client_signature,
        who_should_sign_document,
        deel_template_type,

        -- Numerics
        expected_quantity_of_files,

        -- Booeleans
        is_required,
        null::boolean as is_client_signature_required,

        -- Dates

        -- Timestamps
        required_since::timestamp_tz as required_since,
        disabled_at::timestamp_tz as disabled_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'worker_document_requirements') }}
    where "_meta/op" != 'd'
)

select *
from final
