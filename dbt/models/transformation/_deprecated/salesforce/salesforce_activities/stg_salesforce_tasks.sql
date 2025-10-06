{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'task_id',
    on_schema_change='sync_all_columns',
    enabled = false
) }}

select
    tt.id as task_id,
    tt.created_date,
    tt.created_by_id,
    tt.last_modified_by_id,
    tt.last_modified_date,
    tt.completed_date_time as end_date_time,

    tt.who_id,
    tt.what_id,
    tt.who_count,
    tt.what_count,
    tt.owner_id,
    tt.account_id,
    tt.gong_gong_selected_process_c,
    tt.system_modstamp,
    tt.is_recurrence,
    tt.call_duration_in_seconds,

    tt.type,
    tt.task_subtype,
    tt.subject,
    tt.description,
    tt.activity_date,
    tt.inbound_product_interest_c as inbound_product_interest,
    tt.response_status_cp_c as response_status_cp,

    tt._fivetran_synced,
    tt.is_deleted
from
    {{ source('salesforce','task') }} as tt

{% if is_incremental() %}
    where tt.last_modified_date > (select max(last_modified_date) from {{ this }})
{% endif %}
