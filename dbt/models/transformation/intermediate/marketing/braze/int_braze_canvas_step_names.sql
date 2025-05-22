-- int_braze_canvas_step_names

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['bi_daily']
  )
}}

with final as (
    select *
    from
        {{ ref('stg_braze__canvas_step_names') }}
    group by
        all
)

select * from final
