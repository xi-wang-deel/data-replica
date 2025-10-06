--stg_google_sheets_deel__slack_deal_desk_requests_resolution_rating.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['agent', 'rating_by', 'timestamp', '_row']) }} as slack_deal_desk_requests_resolution_rating_id,
        _row::integer as row_number,

        -- Strings
        agent::varchar as agent_name,
        rating_by::varchar as resolution_rating_submitted_by_email,
        slack_url_request::varchar as slack_channel_message_url,

        -- Numerics
        satisfaction_rating::integer as resolution_rating,

        -- Timestamps
        try_to_timestamp(timestamp, 'MON DD, YYYY, HH12:MI:SS AM') as resolution_rating_submitted_at,
        inserted_at::timestamp as inserted_at
    from {{ source('google_sheets_inhouse_ingestion', 'deel_sales_desk_resolution_rating') }}
)

select *
from final
