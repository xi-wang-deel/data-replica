{{ config(
    materialized = 'incremental',
    schema = 'salesforce',
    tags = ['salesforce'],
    unique_key = 'task_id'
) }}

select
    tt.id as task_id,
    tt.created_date,
    tt.created_by_id,
    tt.last_modified_by_id,
    tt.last_modified_date,

    tt.who_id,
    tt.what_id,
    tt.who_count,
    tt.what_count,
    tt.owner_id,
    assigned.user_name as assigned,
    tt.account_id,
    tt.gong_gong_selected_process_c,
    tt.system_modstamp,
    tt.is_recurrence,
    tt.call_duration_in_seconds,
    tt.designated_assignee_cp_c,


    tt.type,
    tt.task_subtype,
    tt.subject,
    tt.description,
    tt.activity_date,

    tt._fivetran_synced,
    tt.is_deleted
from 
    {{ source('salesforce','task') }} as tt
    left join {{ source('salesforce','user') }} as assigned
    on tt.owner_id = assigned.USER_ID

{% if is_incremental() %}
    where last_modified_date > (select max(last_modified_date) from {{ this }})
{% endif %}