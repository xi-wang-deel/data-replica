-- int_slack_deel__financial_doc_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly'],
  )
}}
--this intermediate layer is used to filter only messages sent through slack channel #financial-doc-request
with final as (
    select

        -- IDs
        channel_message_id,

        -- Strings
        concat(message_analytics['request_users']['Finance Request'][0]::text, '@deel.com') as requester_email,
        message_analytics['Department']::text as department,
        message_analytics['Docoment required']::text as document_required,
        message_analytics['Client Details (Name, address,country, zip code, tax ID)']::text as client_details,
        message_analytics['Contract admin link (Please provide link admin and client email)']::text as contract_admin_link,
        message_analytics['Line Items on the document (what we are billing for and the amount)']::text as line_items_on_the_document,
        message_analytics['Docoment Currency']::text as document_currency,
        message_analytics['Docoment Date to be issue']::text as document_date_to_be_issued,
        concat(message_analytics['request_users']['Country Financial Manager'][0]::text, '@deel.com') as country_financial_manager_email,
        message_analytics['Request Overview (please providea full explantion for the document needed)']::text as request_overview,
        get_path(parse_json(message_data), 'reactions[0].name')::text as emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('stg_slack_deel__channel_messages') }}
    where slack_channel_name = 'financial_doc'
)

select *
from final
