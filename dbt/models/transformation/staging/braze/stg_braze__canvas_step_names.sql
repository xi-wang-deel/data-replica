{{
  config(
    materialized = 'view',
    schema = 'braze_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        api_id as canvas_step_id,
        name as canvas_step_name
    from
        {{ ref('base_braze__canvas_step_names') }} -- we utilize a base file here to get a clean list of current campaign names
)

select * from final
