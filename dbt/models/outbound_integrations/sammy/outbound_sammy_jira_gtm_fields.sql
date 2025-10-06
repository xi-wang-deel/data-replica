-- outbound_sammy_jira_gtm_fields.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'sammy',
    tags = ['daily']
) }}

with jira_gtm_fields as (
    select

        -- IDs
        fact_jira_issues.issue_id as issue_id,

        -- Strings
        fact_jira_issues.issue_key as issue_key,
        fact_jira_issues.release_tier as release_tier,
        (to_char(to_date(fact_jira_issues.current_release_date), 'YYYY-MM-DD')) as current_release_date,
        fact_jira_issues.status_name as status_name,
        fact_jira_issues.issue_summary as issue_summary,
        fact_jira_issues.gtm_who_is_impacted as gtm_who_is_impacted,
        fact_jira_issues.gtm_product_vertical as gtm_product_vertical,
        fact_jira_issues.gtm_product_team as gtm_product_team,
        fact_jira_issues.customfield_10890_documentation_gtm as gtm_documentation,
        fact_jira_issues.gtm_release_type as gtm_release_type,
        fact_jira_issues.gtm_release_impact_scale as gtm_release_impact_scale,
        fact_jira_issues.customfield_19188_product_mkt_risk_score_tech as product_mkt_risk_score_tech,

        -- Booleans
        (case when fact_jira_issues.gtm_release_caused_by_compliance_reason then 'Yes' else 'No' end) as gtm_release_caused_by_compliance_reason,
        (case when fact_jira_issues.customfield_19166_release_has_major_ux_changes then 'Yes' else 'No' end) as release_has_major_ux_changes,
        (case when fact_jira_issues.customfield_19167_release_is_revenue_generating then 'Yes' else 'No' end) as release_is_revenue_generating,
        (case when fact_jira_issues.customfield_19165_requires_in_product_informational_content then 'Yes' else 'No' end)
            as requires_in_product_informational_content,
        (case when fact_jira_issues.customfield_19157_user_impact_benefits then 'Yes' else 'No' end) as user_impact_benefits,
        fact_jira_issues.caused_by_issue_financial_implications as caused_by_issue_financial_implications,

        -- Dates & Timestamps
        (to_char(to_date(fact_jira_issues.resolved_at), 'YYYY-MM-DD')) as resolved_at

    from {{ ref('fact_jira_issues') }} as fact_jira_issues
    where fact_jira_issues.project_key = 'GTM'
)

select *
from
    jira_gtm_fields
