-- stg_deel_public__compliance_digest_newsletter_users

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as compliance_newsletter_user_id,
        public_id as compliance_newsletter_user_uuid,

        lower(email) as user_email,
        lower(frequency) as frequency,
        lower(source) as subscription_source,
        iff(array_size(categories) = 0, null, array_to_string(array_sort(categories), ', ')) as compliance_categories,

        verified_at is not null as is_email_verified,

        verified_at as email_verified_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'compliance_digest_newsletter_users') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
        and {{ exclude_internal_emails('user_email') }}

)

select *
from final
