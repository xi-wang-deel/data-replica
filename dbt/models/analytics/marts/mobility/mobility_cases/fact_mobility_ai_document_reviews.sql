-- fact_mobility_ai_document_reviews

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'document_review_ai_id',
    tags = ['hourly', 'mobility']
  )
}}

-- counting the number of attempts and the number of approvals by the AI
with attempts as (
    select
        document_review_ai_id,
        count(*) as number_of_attempts,
        count_if(is_approved_by_ai = true) as was_approved_by_ai
    from
        {{ ref('stg_deel_mobility__document_reviews_ai_attempt') }}
    group by
        1
),

final as (
    select
        reviews.document_review_ai_id,
        reviews.document_id,
        reviews.updated_by_public_profile_id,
        reviews.status,
        reviews.rejection_reason,
        attempts.number_of_attempts,
        attempts.was_approved_by_ai,
        -- if the AI was correct or incorrect
        case
            when
                attempts.was_approved_by_ai = true and reviews.status = 'ACCEPTED'
                or attempts.was_approved_by_ai = false and reviews.status = 'REJECTED'
                then 'Correct'
            when
                attempts.was_approved_by_ai = true and reviews.status = 'REJECTED'
                or attempts.was_approved_by_ai = false and reviews.status = 'ACCEPTED'
                then 'Incorrect'
            else 'Not reviewed'
        end as ai_result,
        reviews.created_at,
        reviews.updated_at
    from {{ ref('stg_deel_mobility__document_reviews_ai') }} as reviews
        left join attempts
            on reviews.document_review_ai_id = attempts.document_review_ai_id
)

select * from final
