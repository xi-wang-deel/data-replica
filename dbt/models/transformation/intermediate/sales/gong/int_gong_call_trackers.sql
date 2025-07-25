-- int_gong_call_trackers.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily']
) }}

with

gong_calls as (
    select *
    from {{ ref('int_gong_conversations') }}
    where is_call
        and number_of_attendees > 1
        and only_deel_attendees = false
        and call_duration_minutes is not null
),

conversation_trackers as (
    select *
    from {{ ref('int_gong_conversation_trackers') }}
    where tracker_name is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['gc.conversation_id', 'ct.tracker_name', 'ct.tracker_type']) }} as unique_key,
        gc.conversation_id,
        gc.conversation_key,
        gc.owner_id,
        gc.conversation_title,
        gc.call_language,
        gc.conversation_start_date,
        gc.call_duration_minutes,
        gc.participant_email_list,
        gc.salesforce_user_id_list,
        gc.number_of_attendees,
        gc.number_of_deel_attendees,
        gc.only_deel_attendees,
        ct.tracker_type,
        ct.tracker_name,
        coalesce(ct.conversation_primary_product_code, 'no_primary_product') as conversation_primary_product_code,
        ct.tracker_count

    from gong_calls as gc
        left join conversation_trackers as ct
            on gc.conversation_key = ct.conversation_key
)

select * from final