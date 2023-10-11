-- stg_deel_eor_experience__amendment_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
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
        signed_at,
        eor_signed_at,
        created_at,
        updated_at,
        deleted_at

    from {{ source('deel_eor_experience', 'amendment_documents') }}
    where _fivetran_deleted = false
)

select *
from final
