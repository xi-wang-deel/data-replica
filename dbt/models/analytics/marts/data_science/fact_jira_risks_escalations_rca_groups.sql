-- fact_jira_risks_escalations_rca_groups

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- Primary Key
        pk,

        -- IDs
        jira_issue_id,
        group_id,

        -- Strings
        gtm_product_vertical,
        gtm_engineering_manager,
        gtm_product_head,
        gtm_product_director,
        gtm_lead_product_ops,
        gtm_product_ops_manager,
        gtm_this_ticket_is_related_to,
        gtm_product_feature,
        group_summary,
        escalation_or_risk,
        gtm_product_team,
        issue_type,
        analysed_month,
        gtm_product_designer,

        -- Numerics
        group_cohort_number,

        -- Booleans

        -- Dates

        -- Timestamps
        analysis_saved_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_data_science_deel__risks_escalations_rca_groups') }}
)

select *
from final
