-- stg_data_science_deel__risks_escalations_rca_groups

{{
  config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'group_id', 'group_summary']) }} as pk,

        -- IDs
        issue_id as jira_issue_id,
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
        to_date(analysed_month, 'YYYYMMDD') as analysed_month,
        gtm_product_designer,

        -- Numerics
        "GROUP" as group_cohort_number,

        -- Booleans

        -- Dates

        -- Timestamps
        saved_at as analysis_saved_at

        -- Semi-structured data

        -- Other

    from {{ source('data_science', 'risks_escalations_rca_groups') }}
)

select *
from final
