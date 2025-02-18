-- fact_jira_risks_escalations_rca_groups

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_daily']
) }}

with jira_rca_groups as (
    select *
    from {{ ref('stg_data_science_deel__risks_escalations_rca_groups') }}
),

jira_issues as (
    select
        issue_id,
        issue_key
    from
        {{ ref('int_jira_deel__issues') }}
),

final as (
    select
        -- Primary Key
        rca.pk,

        -- IDs
        rca.jira_issue_id,
        rca.group_id,

        -- Strings
        ji.issue_key as jira_issue_key,
        rca.gtm_product_vertical,
        rca.gtm_engineering_manager,
        rca.gtm_product_head,
        rca.gtm_product_director,
        rca.gtm_lead_product_ops,
        rca.gtm_product_ops_manager,
        rca.gtm_this_ticket_is_related_to,
        rca.gtm_product_feature,
        rca.group_summary,
        rca.escalation_or_risk,
        rca.gtm_product_team,
        rca.issue_type,
        rca.analysed_month,
        rca.gtm_product_designer,

        -- Numerics
        rca.group_cohort_number,

        -- Booleans

        -- Dates

        -- Timestamps
        rca.analysis_saved_at

        -- Semi-structured data

        -- Other

    from
        jira_rca_groups as rca
        left join jira_issues as ji
            on rca.jira_issue_id = ji.issue_id

)

select *
from final
