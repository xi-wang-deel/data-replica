-- eor_perfect_onboarding_metric_calculations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        contract_oid,
        eor_signed_ea_at,
        speed_onboarding_duration,
        speed_start_date_delayed,
        support_opened_tickets,
        support_ai_conv,
        support_ai_conv_feedback,
        satisfaction_csat,
        satisfaction_nps,
        accuracy_redlines,
        accuracy_amendments,
        accuracy_doc_rejections,
        speed_score,
        support_score,
        satisfaction_score,
        accuracy_score,
        final_score,
        final_score_based_on_worst_category
    from {{ ref('int_eor_perfect_onboarding_metric_calculations') }}
)

select *
from final
