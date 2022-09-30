{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with linked_to_withdrawal as (
    select
        withdrawal_notification_id,
        dbt_valid_from as linked_to_withdrawal_timestamp,
        payment_id,
        lag(payment_id) over (partition by withdrawal_notification_id order by dbt_valid_from) as previous_payment_id
    from
        {{ ref('withdrawal_notification_snapshot') }} wn
    where created_at >= '2022-01-01'
    and wn._fivetran_deleted = false
    qualify ifnull(lag(payment_id) over (partition by withdrawal_notification_id order by dbt_valid_from), 0) != wn.payment_id
),

first_linked_to_withdrawal as (
    select
        withdrawal_notification_id,
        min(linked_to_withdrawal_timestamp) as linked_to_withdrawal_timestamp
    from linked_to_withdrawal
    group by 1
),

status_change as (
    select
        withdrawal_notification_id,
        dbt_valid_from as status_change_timestamp,
        ops_review_status as new_status,
        lag(ops_review_status) over (partition by withdrawal_notification_id order by dbt_valid_from) as old_status
    from
        {{ ref('withdrawal_notification_snapshot') }} wn
    where created_at >= '2022-01-01'
    and wn._fivetran_deleted = false
    qualify ifnull(lag(ops_review_status) over (partition by withdrawal_notification_id order by dbt_valid_from), 'x') != wn.ops_review_status
),

moved_to_in_progress as (
    select
        withdrawal_notification_id,
        min(status_change_timestamp) as moved_to_in_progress_timestamp
    from status_change
    where new_status = 'IN_PROGRESS'
    group by 1
),

moved_to_completed as (
    select
        withdrawal_notification_id,
        min(status_change_timestamp) as moved_to_completed_timestamp
    from status_change
    where new_status = 'COMPLETED'
    group by 1
)

select
    wns.withdrawal_notification_id,
    wns.payment_id,
    wns.provider,
    wns.external_ref,
    wns.notification_type,
    wns.ops_review_status,
    wns.notes,
    wns.data,
    wns.rfi_type,
    wns.is_known_error,
    wns.completed_at,
    wns.created_at,
    wns.updated_at,
    ltw.linked_to_withdrawal_timestamp,
    mtip.moved_to_in_progress_timestamp,
    mtc.moved_to_completed_timestamp,
    p.created_at as linked_payment_created_at,
    p.payment_id is not null as is_linked_to_payment,
    timestampdiff(hour, p.created_at, wns.created_at) / 24 as days_payment_created_to_notification_created,
    timestampdiff(hour, wns.created_at, ltw.linked_to_withdrawal_timestamp) / 24 as days_notification_created_to_linked_to_payment,
    timestampdiff(hour, ltw.linked_to_withdrawal_timestamp, mtc.moved_to_completed_timestamp) / 24 as days_linked_to_payment_to_completed,
    timestampdiff(hour, p.created_at, mtc.moved_to_completed_timestamp) / 24 as days_payment_created_to_completed
from
    {{ active_snapshot('withdrawal_notification_snapshot') }} wns
left join {{ ref('fact_payments') }} p
    on p.payment_id = wns.payment_id
left join first_linked_to_withdrawal ltw
    on ltw.withdrawal_notification_id = wns.withdrawal_notification_id
left join moved_to_in_progress mtip
    on mtip.withdrawal_notification_id = wns.withdrawal_notification_id
left join moved_to_completed mtc
    on mtc.withdrawal_notification_id = wns.withdrawal_notification_id
