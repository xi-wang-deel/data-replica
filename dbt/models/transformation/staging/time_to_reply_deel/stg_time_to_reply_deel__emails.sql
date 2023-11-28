-- stg_time_to_reply_deel__emails

{{
  config(
    materialized = 'view',
    unique_key = 'timetoreply_id',
    schema = 'time_to_reply_deel',
    tags = ['daily']
  )
}}

with transformed_emails as (
    select
        *,
        case
            when len(_file) = 12 then to_date(left(_file, 8), 'YYYYMMDD')
            else to_date(replace(right(_file, 14), '.csv', ''))
        end as dt
    from {{ source('email_ingestor', 'time_to_reply_emails') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dt', '_line']) }} as timetoreply_id,
        _line,

        -- Strings
        email,

        -- Numerics
        conversations_total,
        conversations_inbound,
        conversations_outbound,
        conversations_internal,
        conversations_with_replies,
        emails_received_total,
        emails_received_first,
        emails_received_replies,
        emails_received_forwards,
        emails_received_follow_ups,
        emails_sent_total,
        emails_sent_first,
        emails_sent_replies,
        emails_sent_forwards,
        emails_sent_follow_ups,
        avg_overall_reply_time_with_business_hours_seconds,
        avg_overall_reply_time_no_business_hours_seconds,
        avg_first_reply_time_with_business_hours_seconds,
        avg_first_reply_time_no_business_hours_seconds,
        avg_time_to_forward_with_business_hours_seconds,
        avg_time_to_forward_no_business_hours_seconds,
        _of_messages_replied_to_in_under_02_h_00_m,
        _of_messages_replied_to_in_under_04_h_00_m,
        _of_messages_replied_to_in_under_08_h_00_m,
        _of_messages_replied_to_in_under_16_h_00_m,

        -- Booleans

        -- Dates
        dt,

        -- Timestamps
        _modified,
        _fivetran_synced

        -- JSON
    from transformed_emails
    where email != 'Company Overall'
)

select *
from final
