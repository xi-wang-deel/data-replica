-- stg_deel_public__automation_rules.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as automation_rule_id,
        rulename as name,
        type,
        active as is_active
    from {{ source('deel_public', 'automationrules') }}
    where _fivetran_deleted = false
)

select *
from final
