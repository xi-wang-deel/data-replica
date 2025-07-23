-- fact_intryc_disputes.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
) }}

with intryc_disputes as (
    select *
    from {{ ref('int_intryc_disputes') }}
),

final as (
    select
        --Primary Key
        di.pk,

        -- IDs
        di.dispute_id,
        di.intryc_ticket_id,
        di.evaluation_id,
        di.zendesk_ticket_id,
        di.dispute_score_id,

        -- Strings
        di.dispute_status,
        di.dispute_outcome,
        di.disputant_name,
        di.disputant_email,
        di.evaluator_name,
        di.evaluator_email,
        di.resolved_by_name,
        di.resolved_by_email,
        di.criterion_name,
        di.dispute_comments,
        di.disputant_comment,
        di.resolution_comment,

        -- Numerics
        di.disputed_rating_score,
        di.proposed_rating_score,


        -- Booleans
        di.is_accepted,

        -- Dates

        -- Timestamps
        di.created_at,
        di.updated_at,
        di.submitted_at

    -- Semi-structured data

    from
        intryc_disputes as di
)

select *
from final
