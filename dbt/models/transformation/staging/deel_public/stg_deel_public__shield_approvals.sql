-- stg_deel_public__shield_approvals.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'shield_approval_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as shield_approval_id,
        contract_id,

        -- Strings
        type,
        contract_name,
        job_title,
        contract_scope,
        notice_period,
        special_clauses,
        additional_documents,
        seniority_level,
        wav_review,


        -- Numerics

        -- Booleans
        is_active,

        -- Timestamps

        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'shield_approvals') }}
    where _fivetran_deleted = false
)

select *
from final
