-- stg_api__cursor_api_daily_usage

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
        {{ dbt_utils.generate_surrogate_key(['user_id', 'date']) }} as cursor_daily_usage_id,
        -- IDs
        user_id,

        -- Strings
        client_version,
        tab_most_used_extension,
        most_used_model,
        apply_most_used_extension,
        email,

        -- Numerics
        coalesce(composer_requests, 0) as composer_requests,
        coalesce(accepted_lines_deleted, 0) as accepted_lines_deleted,
        coalesce(total_applies, 0) as total_applies,
        coalesce(total_tabs_shown, 0) as total_tabs_shown,
        coalesce(total_lines_added, 0) as total_lines_added,
        coalesce(api_key_reqs, 0) as api_key_reqs,
        coalesce(accepted_lines_added, 0) as accepted_lines_added,
        coalesce(chat_requests, 0) as chat_requests,
        coalesce(total_tabs_accepted, 0) as total_tabs_accepted,
        coalesce(usage_based_reqs, 0) as usage_based_reqs,
        coalesce(bugbot_usages, 0) as bugbot_usages,
        coalesce(cmdk_usages, 0) as cmdk_usages,
        coalesce(subscription_included_reqs, 0) as subscription_included_reqs,
        coalesce(total_rejects, 0) as total_rejects,
        coalesce(agent_requests, 0) as agent_requests,
        coalesce(total_lines_deleted, 0) as total_lines_deleted,
        coalesce(total_accepts, 0) as total_accepts,

        -- Booleans
        is_active,

        -- Dates
        cast(date as date) as usage_date

        -- Timestamps

        -- Semi-structured data

        -- Other

    from {{ source('api', 'cursor_api_daily_usage') }}
)

select *
from final
