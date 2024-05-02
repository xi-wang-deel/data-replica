-- fact_g2n_generation.sql

{{ config(
    materialized = 'table',
    unique_key = 'async_task_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with g2n_generation as (
    select
        *,
        row_number() over (partition by payroll_event_id order by task_ended_at desc) as g2n_generation_ranking
    from {{ ref('stg_deel_public__async_tasks') }}
    where task_type = 'generateEORDeelG2NReport'
),

final as (
    select
        -- IDs
        async_task_id,
        payroll_event_id,

        -- Strings
        task_description as g2n_generation_description,
        task_status as g2n_generation_status,

        -- Numerics

        -- Booleans
        g2n_generation_ranking = 1 as is_last_g2n_generation_in_cycle,

        -- Dates

        -- Timestamps
        task_started_at as g2n_generation_started_at,
        task_ended_at as g2n_generation_ended_at

    from g2n_generation as g
)

select *
from final
