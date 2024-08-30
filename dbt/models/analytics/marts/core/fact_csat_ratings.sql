-- fact_csat_ratings.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with topics as (

    select
        product_review_id,
        array_to_string(array_sort(array_unique_agg(topic)), ', ') as topics
    from {{ ref('stg_deel_public__product_review_topics') }}
    group by 1

),

final as (
    select
        p.review_id,
        p.product,
        p.additional_info['contractId']::string as contract_oid,
        p.additional_info['clientId']::string as client_id,
        p.profile_id,
        p.rating,
        p.action,
        p.category,
        p.message,
        p.message_category,
        p.team_name,
        p.product_vertical,
        t.topics,
        p.open_replay_session_id,
        p.created_at,
        p.updated_at
    from {{ ref('stg_deel_public__product_reviews') }} as p
        left join topics as t
            on p.review_id = t.product_review_id
)

select *
from final
