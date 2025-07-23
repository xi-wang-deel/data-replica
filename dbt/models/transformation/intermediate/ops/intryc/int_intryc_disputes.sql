-- int_intryc_disputes.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with
intryc_disputes as ( -- CTE to get intryc disputes
    select *
    from {{ ref('stg_intryc_deel__disputes') }}
),

intryc_disputes_scores as (--CTE to get disputes details
    select *
    from {{ ref('stg_intryc_deel__dispute_scores') }}
),

final as (
    select
        --Primary Key
        {{ dbt_utils.generate_surrogate_key(['di.dispute_id', 'ds.dispute_score_id']) }} as pk,

        -- IDs
        di.dispute_id,
        di.intryc_ticket_id,
        di.evaluation_id,
        di.zendesk_ticket_id,
        ds.dispute_score_id,

        -- Strings
        di.dispute_status,
        di.dispute_outcome,
        di.disputant_name,
        di.disputant_email,
        di.evaluator_name,
        di.evaluator_email,
        di.resolved_by_name,
        di.resolved_by_email,
        ds.criterion_name,
        ds.dispute_comments,
        ds.disputant_comment,
        ds.resolution_comment,

        -- Numerics
        ds.disputed_rating_score,
        ds.proposed_rating_score,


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
        left join intryc_disputes_scores as ds
            on di.dispute_id = ds.dispute_id
)

select *
from final
