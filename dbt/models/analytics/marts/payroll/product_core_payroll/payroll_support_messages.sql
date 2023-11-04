-- payroll_support_messages.sql

{{ config(
    materialized = 'table',
    unique_key = 'payroll_support_request_message_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['bi_daily']
) }}

with final as (
    select
        m.payroll_support_request_message_id,
        m.payroll_support_request_id,
        m.zendesk_comment_id,
        m.file_id,
        m.created_by_profile_id as message_creator_profile_id,
        r.zendesk_ticket_id,
        r.legal_entity_id,
        r.payroll_event_id,
        r.affected_employee_contract_id,
        r.created_by_profile_id as request_creator_profile_id,

        -- Strings
        r.payroll_event_version,
        r.status as request_status,
        r.subject as request_subject,
        r.payroll_step,
        m.content as message_content,
        m.created_by_type as message_creator_type,
        m.created_by_name as message_creator_name,

        -- Numerics
        timestampdiff(hour, r.created_at, r.closed_at) as hours_to_close_request,

        -- Booleans
        m.was_created_by_deel,
        r.does_affect_all_employees,

        -- Timestamps
        r.created_at as request_created_at,
        m.created_at as message_created_at,
        m.updated_at as message_updated_at,
        m.seen_by_client_at as message_seen_by_client_at,
        m.sent_at as message_sent_at,
        r.closed_at as request_closed_at
    from
        {{ ref('stg_deel_public__payroll_support_request_messages') }} as m
        left join {{ ref('stg_deel_public__payroll_support_requests') }} as r
            on r.payroll_support_request_id = m.payroll_support_request_id
)

select *
from final
