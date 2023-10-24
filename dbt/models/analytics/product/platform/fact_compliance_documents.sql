-- fact_compliance_documents.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product'],
    persist_docs={"relation": true, "columns": true}
) }}

with final as (

    select
        file_id,
        requirement_id,
        type,
        contractor_profile_id,
        file_created_at,
        title,
        is_optional,
        deel_fillable,
        can_submit_on_platform,
        is_submitted_on_platform,
        state,
        country,
        first_rejection_reason,
        first_rejection_reason_message

    from
        {{ ref('int_compliance_documents') }}

)

select *
from final
