--int_work_statements.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "contracts",
    tags = ["hourly"]
) }}

-- this is the timestamp of the invite sent by the client to a teammate (also client) to sign the contract on their behalf
with invite_sent_at as (
    select
        work_statement_id,
        -- taking the last invitation in case of multiple invitations sent
        max(created_at) as invite_sent_at
    from {{ ref('stg_deel_public__invites') }}
    group by 1
)

select

        -- IDs
        ws.work_statement_id,
        ws.job_title_id,
        ws.delegatee_id,
        ws.seniority_id,
        ws.contract_id,
        ws.last_edited_by_profile_id,
        ws.signed_by_client_profile_id,
        ws.creator_profile_id,
        ws.client_id,
        ws.client_sign_status_changed_by_profile_id,
        ws.contractor_sign_status_changed_by_profile_id,
        ws.signed_by_contractor_profile_id,
        ws.public_id,

        -- Strings
        ws.scale,
        ws.cycle_scale,
        ws.attachment,
        ws.scope,
        ws.client_signature,
        ws.currency,
        ws.payment_due_type,
        ws.special_clause,
        ws.custom_name,
        ws.job_title_name,
        ws.status,
        ws.attachment_filename,
        ws.contractor_signature,
        ws.contractor_sign_status,
        ws.client_sign_notes,
        ws.contractor_sign_notes,
        ws.client_sign_status,
        ws.sign_status,

        -- Numerics
        ws.custom_payment_due_days,
        ws.first_payment,
        ws.rate,
        ws.first_cycle_day,
        ws.second_cycle_day,
        ws.cycle_end,
        ws.payment_due_days,
        ws.cycle_end_type,
        ws.termination_notice_days,
        ws.document_renderer_type,

        -- Booleans
        ws.is_pay_before_weekends,
        ws.is_only_client_reports,

        -- Dates
        ws.first_pay_date,
        ws.completion_date,
        ws.effective_date,
        coalesce(lead(ws.effective_date) over (partition by ws.contract_id order by ws.effective_date asc), current_date) as next_or_current_effective_date,
        ws.first_pay_plain_date,
        ws.completion_plain_date,
        ws.effective_plain_date,
        ws.to_be_applied_date,
        ws.closest_affected_pay_date,

        -- Timestamps
        ws.created_at,
        ws.updated_at,
        isa.invite_sent_at,
        ws.contractor_signed_at,
        ws.contractor_sign_status_changed_at,
        ws.client_signed_at,
        ws.attachment_updated_at,
        ws.signed_at,
        ws.last_edited_at,
        ws.expected_delete_as_declined_at,
        ws.expected_remind_to_approve_at,
        ws.reminded_to_approve_at,
        ws.deleted_at,
        -- Semi-structured data
        ws.amended_fields

from
    {{ ref('stg_deel_public__work_statements') }} as ws
    left join invite_sent_at as isa
        on ws.work_statement_id = isa.work_statement_id
