-- stg_data_science_deel__deel_ai_tagging_contextual_root_cause_salesforce

{{
  config(
    materialized = 'table',
    schema = 'data_science_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        interaction_key,

        -- Strings
        lower(contextual_root_cause) as ai_root_cause_category,
        lower(contextual_subcategory) as ai_root_cause_subcategory,
        contextual_subcategory_summary as ai_root_cause_summary,
        contextual_subcategory_top_issues as ai_root_cause_top_issues,
        issue_itemised as ai_issues_summary,

        -- Numerics
        contextual_root_cause_probability as ai_root_cause_category_probability,
        contextual_subcategory_probability as ai_root_cause_subcategory_probability,
        -- Booleans
        -- Dates

        -- Timestamps
        saved_at

        -- Semi-structured data

    from {{ source('data_science', 'deel_ai_tagging_contextual_root_cause_salesforce') }}
)

select *
from final
qualify row_number() over (partition by interaction_key order by ai_root_cause_category_probability desc, ai_root_cause_subcategory_probability desc, saved_at asc) = 1 -- this is patch work until we decide how to report on multiple categories for a single conversation id
