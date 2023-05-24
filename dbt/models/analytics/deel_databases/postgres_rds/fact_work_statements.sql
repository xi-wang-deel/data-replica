{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

-- this is the timestamp of the invite sent by the client to a teammate (also client) to sign the contract on their behalf
with invite_sent_at as (
    select
        work_statement_id,

        -- taking the last invitation in case of multiple invitations sent
        max(created_at) as invite_sent_at
    from {{ ref('stg_deel_public__invites') }}
    group by
        1
)

select
    -- IDs
    wss.work_statement_id,
    wss.contract_id,
    wss.client_id,
    wss.delegatee_id,
    wss.job_title_id,
    wss.seniority_id,

    -- Strings
    wss.job_title_name,
    wss.status,
    wss.scale,
    wss.scope,
    wss.cycle_scale,
    wss.cycle_end_type,
    wss.payment_due_type,
    wss.client_signature,
    wss.contractor_signature,
    wss.currency,
    wss.attachment,
    wss.custom_name,

    -- Numerics
    wss.rate,
    wss.first_cycle_day,
    wss.second_cycle_day,
    wss.cycle_end,
    wss.custom_payment_due_days,
    wss.payment_due_days,
    wss.first_payment,
    wss.termination_notice_days,

    -- Booleans
    wss.is_only_client_reports,
    wss.is_pay_before_weekends,

    -- Dates

    -- Timestamps
    wss.first_pay_date,
    wss.client_signed_at,
    isa.invite_sent_at,
    wss.contractor_signed_at,
    wss.effective_date,
    wss.completion_date,
    wss.signed_at,
    wss.created_at,
    wss.updated_at,
    wss.deleted_at,

    -- Semi-structured data
    wss.amended_fields

from
    {{ active_snapshot('work_statements_snapshot') }} as wss
    left join invite_sent_at as isa
        on wss.work_statement_id = isa.work_statement_id
