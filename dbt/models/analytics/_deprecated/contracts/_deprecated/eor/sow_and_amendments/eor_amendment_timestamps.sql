{{ config(
    materialized = "table",
    unique_key = 'eor_sow_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ['hourly', 'eor'],
    enabled = False
) }}

select
    -- IDs
    eor_sow_id,

    -- Strings
    amendment_type,
    actioner_email,
    requester_name,
    requester_email,

    -- Timestamps
    submitted_at,
    first_opened_at,
    last_opened_at,
    first_sow_template_opened_at,
    last_sow_template_opened_at,
    first_sow_template_closed_at,
    last_sow_template_closed_at,
    first_compensation_updated_at,
    last_compensation_updated_at,
    first_sow_sent_at,
    last_sow_sent_at,
    sow_signed_by_client_at,
    sow_signed_by_eor_at,
    first_ea_opened_at,
    last_ea_opened_at,
    first_ea_sent_at,
    last_ea_sent_at,
    ea_signed_by_employee_at,
    ea_signed_by_eor_at,
    rejected_at,
    cancelled_at

from
    {{ ref('int_eor_amendment_timestamps') }}
