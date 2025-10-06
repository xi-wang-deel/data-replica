-- stg_deel_public__daily_digest_email_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id,
        organization_id,
        is_active
    from
        {{ source('deel_public', 'daily_digest_email_settings') }}
    where _fivetran_deleted = false
)

select *
from final
