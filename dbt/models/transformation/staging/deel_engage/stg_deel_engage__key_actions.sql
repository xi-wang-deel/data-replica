-- stg_deel_engage__key_actions.sql

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'action',
    tags = ['daily', 'engage']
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
