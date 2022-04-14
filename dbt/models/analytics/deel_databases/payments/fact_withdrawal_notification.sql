{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    withdrawal_notification_id,
    payment_id,
    provider,
    external_ref,
    notification_type,
    ops_review_status,
    notes,
    data,
    completed_at,
    created_at,
    updated_at
from
    {{ active_snapshot('withdrawal_notification_snapshot') }}

-- delete this after this gets resolved https://support.fivetran.com/hc/en-us/requests/83220
union
select
    id::int as withdrawal_notification_id, 
    payment_id::int as payment_id,
    provider,
    external_ref,
    notification_type,
    ops_review_status,
    notes,
    parse_json(data) as data,
    completed_at::timestamp_tz as completed_at,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at
from {{ ref('deel_payments_WithdrawalNotification') }}

