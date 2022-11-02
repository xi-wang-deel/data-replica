{{ config(
    materialized = 'incremental',
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'event_id'
) }}

select
    ev.id as event_id,
    ev.created_by_id,
    ev.created_date,
    ev.last_modified_by_id,
    ev.last_modified_date,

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
    ev.designated_assignee_cp_c as assigned,

    ev.type,
    ev.event_subtype,
    ev.subject,
    ev.description,
    ev.activity_date,

    ev._fivetran_synced,
    ev.is_deleted
from 
    {{ source('salesforce','event') }} as ev

{% if is_incremental() %}
    where last_modified_date > (select max(last_modified_date) from {{ this }})
{% endif %}