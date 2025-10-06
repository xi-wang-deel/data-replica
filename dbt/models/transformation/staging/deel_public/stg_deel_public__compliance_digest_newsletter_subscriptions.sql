-- stg_deel_public__compliance_digest_newsletter_subscriptions

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as compliance_newsletter_subscription_id,
        user_id as compliance_newsletter_user_id,

        country as country_code,

        created_at,
        updated_at

    from {{ source('deel_public', 'compliance_digest_newsletter_subscriptions') }}
    where
        _fivetran_deleted = false
        and deleted_at is null

)

select *
from final
