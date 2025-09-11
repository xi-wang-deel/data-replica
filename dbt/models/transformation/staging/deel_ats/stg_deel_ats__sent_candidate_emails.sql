-- stg_deel_ats__sent_candidate_emails

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as sent_candidate_emails_id,
        -- IDs
        candidate_id,
        organization_id,
        application_id,
        sent_by_hris_organization_user_id,

        -- Strings
        subject,
        body,
        sender_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        sent_at::timestamp_tz as sent_at,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,

        -- Semi-structured data
        parse_json(recipient_bcc::varchar) as recipient_bcc,
        parse_json(recipient_cc::varchar) as recipient_cc,
        parse_json(recipient_to::varchar) as recipient_to

        -- Other

    from {{ source('deel_ats_stream', 'sent_candidate_emails') }}
    where "_meta/op" != 'd'
)

select *
from final
