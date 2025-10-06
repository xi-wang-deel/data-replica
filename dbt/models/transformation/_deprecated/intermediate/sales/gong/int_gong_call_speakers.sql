-- int_gong_call_speakers.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['bi_daily'],
    enabled = false
) }}


with parsed_data as (
    select
        conversation_key,
        updated_at,
        parse_json(transcript) as json_object
    from {{ ref('stg_gong_data_cloud__call_transcripts') }}

),

flattened_data as (
    select
        pd.conversation_key,
        pd.updated_at,
        f.value as conversation_item,
        f.index as item_index
    from parsed_data as pd,
        lateral flatten(input => pd.json_object) as f

),

sentences as (
    select
        fd.conversation_key,
        fd.updated_at,
        fd.item_index,
        fd.conversation_item:speakerId::string as speaker_id,
        f.value as sentence,
        f.index as sentence_index
    from flattened_data as fd,
        lateral flatten(input => fd.conversation_item:sentences) as f

),

all_user_sentences as (
    select
        conversation_key,
        updated_at,
        item_index,
        speaker_id,
        sentence_index,
        sentence:start::int as start_time,
        sentence:end::int as end_time,
        sentence:text::string as sentence_text
    from sentences
    qualify row_number() over (partition by conversation_key, speaker_id, start_time order by updated_at) = 1 -- needed to remove duplicated rows

),

speaker_user_data as ( --Get the time each speaker spoke per call
    select
        aus.conversation_key,
        aus.speaker_id,
        cp.user_id,
        aus.start_time,
        aus.end_time,
        max(aus.end_time) over (partition by aus.conversation_key) as max_end_time,
        div0(aus.end_time - aus.start_time, 1000) as time_talking_in_seconds,
        sum(time_talking_in_seconds) over (partition by aus.conversation_key, cp.user_id) as total_time_talking,
        div0(max_end_time, 1000) as call_duration_in_seconds
    from all_user_sentences as aus

        inner join {{ ref('stg_gong_data_cloud__conversation_participants') }} as cp
            on aus.speaker_id = cp.speaker_id

    where cp.user_id is not null
),

user_stats as (
    select
        ss.conversation_key,
        ss.user_id,
        gu.email_address,
        gu.first_name,
        gu.last_name,
        gu.job_title,
        gc.conversation_start_date,
        max(ss.total_time_talking) as user_time_talking_seconds,
        max(ss.call_duration_in_seconds) as call_duration_seconds,
        max(ss.total_time_talking) / max(ss.call_duration_in_seconds) as proportion_time_user_talking
    from speaker_user_data as ss

        left join {{ ref('stg_gong_data_cloud__users') }} as gu
            on ss.user_id = gu.user_id

        left join {{ ref('int_gong_conversations') }} as gc
            on ss.conversation_key = gc.conversation_key

    group by all

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['us.conversation_key', 'us.user_id']) }} as unique_key,
        us.conversation_key,
        us.user_id,
        us.email_address,
        us.first_name,
        us.last_name,
        us.job_title,
        ud.sales_role,
        us.conversation_start_date,
        us.user_time_talking_seconds,
        us.call_duration_seconds,
        us.proportion_time_user_talking,
        case
            when ud.sales_role in ('GWC', 'AE') or us.job_title like any ('Account Executive%', 'AE%', 'Senior Account Executive%') then 'sales_user'
            else 'non_sales_user'
        end as role_mapping,
        rank() over (partition by us.conversation_key, role_mapping order by us.user_time_talking_seconds) as user_role_speaking_rank
    from user_stats as us

        left join {{ ref('int_salesforce_users_daily') }} as ud
            on
                us.email_address = ud.email
                and us.conversation_start_date = ud.partition_date
    qualify row_number() over (partition by us.conversation_key, us.email_address order by ud.is_active desc) = 1 -- needed to remove duplicated rows that are in the SF users table

)

select * from final
