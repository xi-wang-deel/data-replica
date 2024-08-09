{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "sales",
    tags = ['salesforce'],
    enabled = false
) }}

select
    activity_category,
    activity_id,
    unique_activity_key,
    created_by_id,
    created_date,
    end_date,
    end_date_time,
    prev_end_date_for_owner_and_what,
    gap_in_minutes_between_activities,
    last_modified_by_id,
    last_modified_date,

    who_id,
    what_id,
    who_count,
    what_count,
    owner_id,
    account_id,
    gong_gong_selected_process_c,
    system_modstamp,
    is_recurrence,
    duration_in_minutes,

    activity_type,
    activity_subtype,
    subject,
    description,
    activity_date,
    inbound_product_interest,
    response_status_cp,

    _fivetran_synced
from
    {{ ref('stg_salesforce_activities') }}
