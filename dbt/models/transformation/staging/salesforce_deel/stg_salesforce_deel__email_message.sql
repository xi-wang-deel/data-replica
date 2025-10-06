-- stg_salesforce_deel__email_message

{{
  config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as email_message_id,

        -- IDs
        thread_identifier,
        client_thread_identifier,
        message_identifier,
        parent_id,
        from_id,
        activity_id,
        reply_to_email_message_id,

        -- Strings
        text_body,
        bcc_address,
        sentiment_c as sentiment,
        email_participants_c as email_participants,
        from_address,
        cc_address,
        to_address,
        subject,
        headers,
        source_system_c as source_system,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_date

        -- Semi-structured data

        -- Other

    from {{ source('salesforce', 'email_message') }}
    where _fivetran_deleted = false
)

select *
from final
