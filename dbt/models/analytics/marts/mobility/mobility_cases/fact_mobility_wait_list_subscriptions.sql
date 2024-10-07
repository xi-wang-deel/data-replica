-- fact_mobility_wait_list_subscriptions

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['hourly', 'mobility']
) }}

with final as (
    select
        wait_list_event_id,
        feature,
        profile_id,
        created_at,
        question_1_visa_needed_country,
        question_2_has_entity_in_country,
        question_3_number_of_people_for_visas,
        updated_at
    from {{ ref('stg_deel_public__wait_list_subscriptions') }}
)

select * from final
