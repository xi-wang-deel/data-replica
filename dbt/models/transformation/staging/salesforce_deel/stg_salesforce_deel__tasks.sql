-- stg_salesforce_deel__tasks.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        id as activity_id,
        owner_id as activity_owner_id,
        account_id,
        who_id,
        what_id,
        created_by_id as activity_creator_id,

        -- Strings
        'Task' as activity_category,
        task_subtype as activity_sub_category,
        iff(task_subtype = 'Email', 'Email', type) as activity_type,
        meeting_type_cp_c as meeting_type,
        inbound_product_interest_c as inbound_product_interest,
        response_status_cp_c as response_status,
        subject,
        call_disposition,
        task_type_details_c as task_type_details,
        description,

        -- Numerics
        call_duration_in_seconds as call_duration_seconds,

        -- Booleans
        call_duration_in_seconds > 180 as is_more_than_three_mins,
        no_show_cp_c as is_no_show,

        -- Dates
        created_date::date as created_date,
        activity_date,

        --Timestamps
        created_date as created_at,
        created_date as activity_at,
        completed_date_time as completed_at,
        last_modified_date as last_modified_at
    from
        {{ source('salesforce','task') }}
    where not is_deleted
)

select * from final
