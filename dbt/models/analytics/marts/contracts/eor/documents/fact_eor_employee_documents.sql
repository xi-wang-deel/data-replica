-- fact_eor_employee_documents.sql

{{ config(
    materialized = 'table',
    unique_key = 'id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        -- IDs
        ed.employee_document_id,
        ed.s3_file_id,
        ed.uploader_id,
        ed.employee_id,
        ed.signer_id,
        ed.approver_id,
        ed.template_instance_id,
        ed.eor_contract_id,

        -- Strings
        ed.visibility,
        ed.status,
        ed.signature,
        ed.sharing_details,
        ed.requested_changes,
        ed.approval_request_details,
        ed.state,
        ed.signer_type,
        coalesce(s3.name, ti.name) as file_name,

        -- Timestamps
        ed.email_sent_at,
        ed.approved_at,
        ed.approval_requested_at,
        ed.signed_at,
        ed.created_at,
        ed.updated_at

    from {{ ref('stg_deel_eor_experience__employee_documents') }} as ed
        left join {{ ref('stg_deel_eor_experience__template_instances') }} as ti
            on ed.template_instance_id = ti.template_instance_id
        left join {{ ref('stg_deel_eor_experience__s3_files') }} as s3
            on ed.s3_file_id = s3.s3_file_id

)

select *
from final
