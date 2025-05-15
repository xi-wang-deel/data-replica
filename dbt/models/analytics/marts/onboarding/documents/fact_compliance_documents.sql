-- fact_compliance_documents.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['hourly', 'product'],
) }}

with final as (

    select
        unique_key,
        file_id,
        requirement_id,
        type,
        contractor_profile_id,
        contract_id,
        is_shielded,
        contract_type,
        contract_type_main,
        contract_type_group,
        file_created_at,
        file_updated_at,
        file_approved_at,
        file_first_rejected_at,
        title,
        description,
        is_optional,
        deel_fillable,
        deel_fillable_test_mode_enabled,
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
