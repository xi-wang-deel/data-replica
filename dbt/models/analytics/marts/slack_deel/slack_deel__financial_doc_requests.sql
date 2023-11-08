-- slack_deel__financial_doc_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'slack_deel',
    tags = ['hourly'],
    persist_docs={"relation": true, "columns": true}
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        requester_email,
        department,
        document_required,
        client_details,
        contract_admin_link,
        line_items_on_the_document,
        document_currency,
        document_date_to_be_issued,
        country_financial_manager_email,
        request_overview,
        emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__financial_doc_requests') }}
)

select *
from final
