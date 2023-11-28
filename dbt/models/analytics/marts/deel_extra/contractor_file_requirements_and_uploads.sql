-- contractor_file_requirements_and_uploads.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily']
) }}


-- documents requirements created / sent by the client
with all_documents as (
    select
        worker_document_requirement_id,
        organization_id,
        file_id,
        template_id,
        creator_id,
        name,
        description,
        hiring_types,
        action_required,
        document_type,
        ip,
        expected_quantity_of_files,
        is_required,
        required_since,
        disabled_at as requirement_disabled_at,
        created_at as requirement_created_at,
        updated_at as requirement_updated_at
    from {{ ref('stg_deel_public__worker_document_requirements') }}
),

-- if client adds document from a template
-- case: READ_AND_ACKNOWLEDGE, REVIEW_AND_SIGN
client_templates as (
    select
        template_id,
        title as client_template_title,
        status as client_template_status
    from {{ ref('stg_deel_public__templates') }}
),

-- if client uploads the document
-- case: UPLOAD_DOCUMENT, READ_AND_ACKNOWLEDGE, REVIEW_AND_SIGN
client_files as (
    select
        file_id,
        public_file_key as file_key,
        content_type as file_content_type,
        original_file_name,
        uploader_id as file_uploader_id,
        comment as file_comment,
        created_at as file_created_at
    from {{ ref('stg_deel_public__files') }}
),

-- when employee uploads the document
-- case: UPLOAD_DOCUMENT
employee_files as (
    select
        worker_document_file_id,
        worker_document_requirement_id,
        profile_id as worker_file_profile_id,
        file_id,
        created_at as worker_file_created_at
    from {{ ref('stg_deel_public__worker_document_files') }}
),

-- when employee acknowledges the document
-- case: READ_AND_ACKNOWLEDGE, REVIEW_AND_SIGN
employee_acknowledgements as (
    select
        worker_document_acknowledgement_id,
        worker_document_requirement_id,
        hris_profile_id as acknowledgment_hris_profile_id,
        contract_id as acknowledgment_contract_id,
        profile_id as acknowledgment_profile_id,
        acknowledgement_date_time
    from {{ ref('stg_deel_public__worker_document_acknowledgements') }}
),

-- when employee views the document for the first time
-- case: READ_AND_ACKNOWLEDGE, REVIEW_AND_SIGN
document_has_been_viewed as (
    select
        worker_document_views_id,
        worker_document_requirement_id,
        hris_profile_id as view_hris_profile_id,
        contract_id as view_contract_id,
        view_date_time
    from {{ ref('stg_deel_public__worker_document_views') }}
),

-- join all
final as (
    select
            --worker document requirements
        {{ dbt_utils.generate_surrogate_key([
            'all_docs.worker_document_requirement_id',
            'cl_tem.template_id',
            'c_files.file_id',
            'em_files.worker_document_file_id',
            'em_ack.worker_document_acknowledgement_id',
            'dchbv.worker_document_views_id'
            ]) }}
            as unique_key,
        all_docs.worker_document_requirement_id,
        all_docs.organization_id,
        all_docs.creator_id,
        all_docs.name,
        all_docs.description,
        all_docs.hiring_types,
        all_docs.action_required,
        all_docs.document_type,
        all_docs.ip,
        all_docs.expected_quantity_of_files,
        all_docs.is_required,
        all_docs.required_since,
        all_docs.requirement_disabled_at,
        all_docs.requirement_created_at,
        all_docs.requirement_updated_at,

        -- templates uploaded by the client
        cl_tem.template_id,
        cl_tem.client_template_title,
        cl_tem.client_template_status,

        -- files uploaded by the client
        c_files.file_id,
        c_files.file_key,
        c_files.file_content_type,
        c_files.original_file_name,
        c_files.file_uploader_id,
        c_files.file_comment,
        c_files.file_created_at,

        -- files uploaded by the employee
        em_files.worker_document_file_id,
        em_files.worker_file_profile_id,
        em_files.worker_file_created_at,

        -- files acknowledged by employee
        em_ack.worker_document_acknowledgement_id,
        em_ack.acknowledgment_hris_profile_id,
        em_ack.acknowledgment_contract_id,
        em_ack.acknowledgment_profile_id,
        em_ack.acknowledgement_date_time,

        -- first time view of the file by the employee
        dchbv.worker_document_views_id,
        dchbv.view_hris_profile_id,
        dchbv.view_contract_id,
        dchbv.view_date_time

    from all_documents as all_docs
        left join client_templates as cl_tem
            on all_docs.template_id = cl_tem.template_id
        left join client_files as c_files
            on all_docs.file_id = c_files.file_id
        left join employee_files as em_files
            on all_docs.worker_document_requirement_id = em_files.worker_document_requirement_id
        left join employee_acknowledgements as em_ack
            on all_docs.worker_document_requirement_id = em_ack.worker_document_requirement_id
        left join document_has_been_viewed as dchbv
            on all_docs.worker_document_requirement_id = dchbv.worker_document_requirement_id
)

select *
from final
