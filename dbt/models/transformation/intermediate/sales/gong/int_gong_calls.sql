-- int_gong_calls.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
) }}

with call_recordings as (

    select
        *,
        datediff(minute, start_datetime, end_datetime) as call_duration_minutes
    from {{ ref('stg_gong_data_cloud__call_recordings') }}

),


final as (
    select
        gc.conversation_id as call_id,
        gc.conversation_key,
        gc.owner_id,
        cr.call_duration_minutes,
        gc.call_start_date,
        gc.updated_at
    from {{ ref('stg_gong_data_cloud__calls') }} as gc

        left join call_recordings as cr
            on gc.conversation_key = cr.conversation_key
    where
        true
        and gc.call_start_date >= '2023-01-01'
        and gc.workspace_id = 6675085528863208102
        and lower(gc.status) = 'completed'
)

select * from final
