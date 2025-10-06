-- dim_ai_sow_generation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['daily']
) }}

with ai_sow as (
    select *
    from {{ ref('stg_deel_public__scope_generations') }}
),

final as (
    select
        ai_sow.scope_generation_id,
        ai_sow.public_id,
        ai_sow.draft_quote_id,
        ai_sow.contract_id,
        ai_sow.source_job_title_id,
        ai_sow.source_seniority_id,
        c.hris_profile_id,

        ai_sow.job_title_name,
        ai_sow.seniority_name,
        ai_sow.language_code,
        ai_sow.source_type,
        ai_sow.contract_type,
        ai_sow.result_status,
        ai_sow.generated_content,
        ai_sow.reaction_type,
        ai_sow.feedback_comment,
        case
            when ai_sow.created_at = first_value(ai_sow.created_at) 
                over (partition by ai_sow.contract_id order by ai_sow.created_at) 
            then 'initial'
            else 'regeneration'
        end as generation_type,
        ai_sow.created_at,
        ai_sow.updated_at

    from ai_sow
        inner join {{ ref('stg_deel_public__contract') }} as c
            on ai_sow.contract_id = c.contract_id
)

select *
from final
