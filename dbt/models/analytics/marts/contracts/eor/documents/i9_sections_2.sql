-- i9_sections_2.sql

{{ config(
    materialized = 'table',
    unique_key = 'id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with i9_sections_2 as (
    select *
    from {{ ref('stg_deel_public__i9_sections_2') }}
),

i9_documents as (
-- we only get the last uploaded document per i9 screening
    select *
    from {{ ref('stg_deel_public__i9_documents') }}
    qualify row_number() over (partition by i9_section2_id order by created_at desc) = 1
),

profiles as (
    select
        user_id,
        name,
        username,
        row_number() over (partition by user_id order by created_at desc) as user_id_rank

    from
        {{ ref('int_profile') }}

    qualify user_id_rank = 1
),

final as (
    select

        -- IDs
        i.id,
        i.contract_id,
        i.i9_representative_invitation_id,
        i.reviewer_id,

        -- Strings
        i.representative_zip,
        i.employee_last_name,
        i.employee_middle_name,
        i.representative_title,
        i.representative_first_name,
        i.employee_citizenship,
        i.representative_city,
        i.supporting_document_type,
        i.representative_business_name,
        i.representative_last_name,
        i.representative_business_address,
        i.rejection_reason,
        split_part(i.rejection_reason, ':', 1) as rejection_reason_type,
        i.documents_additional_info,
        i.representative_state,
        i.employee_first_name,
        i.status,
        p.name as reviewer_name,
        p.username as reviewer_username,
        docs.document_name,

        -- Numerics
        -- Dates
        -- Timestamps
        i.rejected_at,
        i.created_at,
        i.updated_at,
        i.approved_at

    from
        i9_sections_2 as i
        left join profiles as p
            on i.reviewer_id = p.user_id
        left join i9_documents as docs
            on i.id = docs.i9_section2_id
)

select *
from final
