-- stg_deel_public__scope_generations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --  IDs
        id as scope_generation_id,
        public_id,
        draft_quote_id,
        contract_id,
        source_job_title_id,
        source_seniority_id,


        -- Strings
        job_title_name,
        seniority_name,
        language_code,
        lower(source_type) as source_type,
        contract_type,
        lower(result_status) as result_status,
        generated_content,
        lower(reaction_type) as reaction_type,
        feedback_comment,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'scope_generations') }}
    where
        _fivetran_deleted = false
)

select *
from final
