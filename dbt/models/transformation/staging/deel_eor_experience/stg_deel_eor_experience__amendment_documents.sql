-- stg_deel_eor_experience__amendment_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
  )
}}

with final as (
    select
        --primary key
        id as amendment_document_id,

        --ids
        amendment_flow_id,
        html_s3_file_id,
        signed_by as signed_by_client_id,

        --strings
        signature,
        eor_signature,
        document_type,

        --numerics
        document_number,

        --booleans
        is_pre_confirmed,

        --timestamps
        signed_at::timestamp_tz as signed_at,
        eor_signed_at::timestamp_tz as eor_signed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at

    from {{ source('deel_eor_experience_stream', 'amendment_documents') }}
    where "_meta/op" != 'd'
)

select *
from final
