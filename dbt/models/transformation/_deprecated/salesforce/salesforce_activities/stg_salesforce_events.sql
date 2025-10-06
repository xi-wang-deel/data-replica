{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'event_id',
    on_schema_change='append_new_columns',
    enabled = false
) }}

select
    ev.id as event_id,
    ev.created_by_id,
    ev.created_date,
    ev.last_modified_by_id,
    ev.last_modified_date,
    ev.activity_date_time,
    ev.start_date_time,
    ev.end_date_time,

    ev.who_id,
    ev.what_id,
    ev.who_count,
    ev.what_count,
    ev.owner_id,
    ev.account_id,
    ev.gong_gong_selected_process_c,
    ev.system_modstamp,
    ev.is_recurrence,
    ev.duration_in_minutes,

    ev.type,
    ev.event_subtype,
    ev.subject,
    ev.description,
    ev.activity_date,
    ev.inbound_product_interest_c as inbound_product_interest,
    ev.meeting_type_cp_c as meeting_type_cp,
    ev.response_status_cp_c as response_status_cp,

    ev._fivetran_synced,
    ev.is_deleted
from
    {{ source('salesforce','event') }} as ev

{% if is_incremental() %}
    where ev.last_modified_date > (select max(last_modified_date) from {{ this }})
{% endif %}
