{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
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
