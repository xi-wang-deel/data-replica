--fact_work_statements.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "core",
    tags = ["hourly", "transform"]
) }}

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
    ws.contract_id,
    ws.client_id,
    ws.delegatee_id,
    ws.job_title_id,
    ws.seniority_id,

    -- Strings
    ws.job_title_name,
    ws.status,
    ws.scale,
    ws.scope,
    ws.cycle_scale,
    ws.cycle_end_type,
    ws.payment_due_type,
    ws.client_signature,
    ws.contractor_signature,
    ws.currency,
    ws.attachment,
    ws.custom_name,
    ws.amended_fields,

    -- Numerics
    ws.rate,
    ws.first_cycle_day,
    ws.second_cycle_day,
    ws.cycle_end,
    ws.custom_payment_due_days,
    ws.payment_due_days,
    ws.first_payment,
    ws.termination_notice_days,

    -- Booleans
    ws.is_only_client_reports,
    ws.is_pay_before_weekends,

    -- Dates
    ws.to_be_applied_date,
    ws.first_pay_date,
    ws.effective_date,
    coalesce(lead(ws.effective_date) over (partition by ws.contract_id order by ws.effective_date asc), current_date)
        as next_or_current_effective_date,
    ws.completion_date,

    -- Timestamps
    ws.client_signed_at,
    isa.invite_sent_at,
    ws.contractor_signed_at,
    ws.signed_at,
    ws.created_at,
    ws.to_be_applied_at,
    ws.updated_at,
    ws.deleted_at

from
    {{ ref('stg_deel_public__work_statements') }} as ws
    left join invite_sent_at as isa
        on ws.work_statement_id = isa.work_statement_id
