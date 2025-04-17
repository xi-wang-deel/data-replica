-- int_gong_call_trackers.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce']
) }}

with gong_calls as (select * from {{ ref('int_gong_calls') }}),

gong_users as (
    select
        user_id,
        manager_id,
        email_address
    from {{ ref('stg_gong_data_cloud__users') }}
),

conversation_trackers as (
    select
        ct.conversation_key,
        tr.tracker_type,
        tr.tracker_name,
        ct.tracker_count
    from {{ ref('stg_gong_data_cloud__conversation_trackers') }} as ct

        left join {{ ref('stg_gong_data_cloud__trackers') }} as tr
            on ct.tracker_id = tr.tracker_id
    where tr.tracker_name is not null
),

call_recordings as (

    select
        conversation_key,
        call_language,
        datediff(minute, start_datetime, end_datetime) as call_duration_minutes
    from {{ ref ('stg_gong_data_cloud__call_recordings') }}

),

call_participants as (

    select
        conversation_key,
        max(count(distinct participant_name)) over (partition by conversation_key) as number_of_attendees,
        max(count(distinct case when participant_email like '%deel.com' then participant_email end))
            over (partition by conversation_key) as number_of_deel_attendees
    from {{ ref('stg_gong_data_cloud__conversation_participants') }}
    where participant_type = 'attendee'
    group by 1
    qualify
        number_of_attendees > 1
        and number_of_attendees != number_of_deel_attendees --removing deel only calls

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['gc.call_id', 'ct.tracker_name', 'ct.tracker_type']) }} as unique_key,
        gc.call_id,
        gc.conversation_key,
        cr.call_language,
        ct.tracker_type as call_tracker_type,
        ct.tracker_name as call_tracker_name,
        gc.call_duration_minutes,
        cp.number_of_attendees,
        cp.number_of_deel_attendees,
        ct.tracker_count,
        gc.call_start_date

    from
        gong_calls as gc
        inner join gong_users as gu
            on gc.owner_id = gu.user_id

        inner join call_recordings as cr
            on gc.conversation_key = cr.conversation_key

        left join conversation_trackers as ct
            on gc.conversation_key = ct.conversation_key

        inner join call_participants as cp
            on gc.conversation_key = cp.conversation_key

)

select * from final
