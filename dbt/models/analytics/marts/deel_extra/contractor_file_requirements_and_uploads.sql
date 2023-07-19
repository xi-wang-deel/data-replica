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
        key as file_key,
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
        {{ dbt_utils.surrogate_key(['ad.worker_document_requirement_id', 'ct.template_id', 'cf.file_id', 'ef.worker_document_file_id', 'ea.worker_document_acknowledgement_id','wv.worker_document_views_id']) }} as unique_key,
        ad.worker_document_requirement_id,
        ad.organization_id,
        ad.creator_id,
        ad.name,
        ad.description,
        ad.hiring_types,
        ad.action_required,
        ad.document_type,
        ad.ip,
        ad.expected_quantity_of_files,
        ad.is_required,
        ad.required_since,
        ad.requirement_disabled_at,
        ad.requirement_created_at,
        ad.requirement_updated_at,

        -- templates uploaded by the client
        ct.template_id,
        ct.client_template_title,
        ct.client_template_status,

        -- files uploaded by the client
        cf.file_id,
        cf.file_key,
        cf.file_content_type,
        cf.original_file_name,
        cf.file_uploader_id,
        cf.file_comment,
        cf.file_created_at,

        -- files uploaded by the employee
        ef.worker_document_file_id,
        ef.worker_file_profile_id,
        ef.worker_file_created_at,

        -- files acknowledged by employee
        ea.worker_document_acknowledgement_id,
        ea.acknowledgment_hris_profile_id,
        ea.acknowledgment_contract_id,
        ea.acknowledgment_profile_id,
        ea.acknowledgement_date_time,

        -- first time view of the file by the employee
        wv.worker_document_views_id,
        wv.view_hris_profile_id,
        wv.view_contract_id,
        wv.view_date_time

    from all_documents as ad
    left join client_templates ct
        on ad.template_id = ct.template_id
    left join client_files cf
        on ad.file_id = cf.file_id
    left join employee_files ef
        on ad.worker_document_requirement_id = ef.worker_document_requirement_id
    left join employee_acknowledgements ea
        on ad.worker_document_requirement_id = ea.worker_document_requirement_id
    left join document_has_been_viewed as wv
        on ad.worker_document_requirement_id = wv.worker_document_requirement_id
)

select *
from final
