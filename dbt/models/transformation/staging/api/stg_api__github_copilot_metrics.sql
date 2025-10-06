-- stg_api__github_copilot_metrics

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs

        -- Strings

        -- Numerics
        total_active_users,
        dotcom_pr_engaged_users,
        dotcom_chat_engaged_users,
        total_engaged_users,
        ide_chat_engaged_users,
        ide_code_completions_engaged_users,

        -- Booleans

        -- Dates

        -- Timestamps
        date,

        -- Semi-structured data
        dotcom_pr_repositories,
        dotcom_chat_models,
        ide_code_completions_editors,
        ide_chat_editors,
        ide_code_completions_languages

        -- Other

    from {{ source('api', 'github_copilot_metrics') }}
)

select *
from final
