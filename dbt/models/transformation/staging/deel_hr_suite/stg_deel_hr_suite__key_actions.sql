-- stg_deel_hr_suite__key_actions

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Strings
        action,
        module
    from {{ ref('deel_engage_key_actions') }}
)

select * from final
