-- stg_deel_public__payroll_support_request_messages.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- Ids
        id as payroll_support_request_message_id,
        payroll_support_request_id,
        public_id,
        zendesk_comment_id,
        file_id,
        created_by_profile_id,

        -- Strings
        content,
        created_by_type,
        created_by_name,

        -- Numerics

        -- Booleans
        created_by_deel as was_created_by_deel,

        -- Timestamps
        created_at,
        updated_at,
        seen_by_client_at,
        sent_to_integration_at,
        sent_at

    from {{ source('deel_public', 'payroll_support_request_messages') }}
    where _fivetran_deleted = false
)

select *
from final
