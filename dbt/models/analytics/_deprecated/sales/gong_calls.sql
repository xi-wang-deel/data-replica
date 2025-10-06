-- gong_calls.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['bi_daily'],
    enabled = false
) }}

with calls_enriched as (
    select
        conversation_id,
        conversation_key,
        conversation_primary_product_code as primary_product_code,
        opportunity_id,
        call_language,
        min_stage_name,
        total_call_duration_minutes,
        total_attendees,
        total_deel_attendees,
        total_product_mentions,
        conversation_start_date
    from {{ ref('int_gong_call_product_enriched') }}
),

speaker_data as (
    select
        conversation_key,
        user_id,
        email_address,
        role_mapping,
        job_title,
        user_time_talking_seconds,
        call_duration_seconds,
        proportion_time_user_talking

    from {{ ref('int_gong_call_speakers') }}
    where user_role_speaking_rank = 1 -- pull out the primary speaker
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ce.conversation_id', 'primary_product_code']) }} as unique_key,
        ce.conversation_id,
        ce.conversation_key,
        ce.opportunity_id,
        ce.call_language,
        ce.min_stage_name,
        ce.primary_product_code,
        sd.call_duration_seconds,
        ce.total_attendees,
        ce.total_deel_attendees,
        ce.total_product_mentions,
        max(case when sd.role_mapping = 'sales_user' then sd.user_id end) as primary_sales_user_id,
        max(case when sd.role_mapping = 'sales_user' then sd.email_address end) as primary_sales_user_email_address,
        max(case when sd.role_mapping = 'sales_user' then sd.job_title end) as primary_sales_user_job_title,
        max(case when sd.role_mapping = 'sales_user' then sd.proportion_time_user_talking end)
            as primary_sales_user_proportion_time_talking,


        max(case when sd.role_mapping = 'non_sales_user' then sd.user_id end) as primary_non_sales_user_id,
        max(case when sd.role_mapping = 'non_sales_user' then sd.email_address end) as primary_non_sales_user_email_address,
        max(case when sd.role_mapping = 'non_sales_user' then sd.job_title end) as primary_non_sales_user_job_title,
        max(case when sd.role_mapping = 'non_sales_user' then sd.proportion_time_user_talking end)
            as primary_non_sales_user_proportion_time_talking,

        ce.conversation_start_date

    from calls_enriched as ce

        left join speaker_data as sd
            on ce.conversation_key = sd.conversation_key
    group by all
)

select * from final
