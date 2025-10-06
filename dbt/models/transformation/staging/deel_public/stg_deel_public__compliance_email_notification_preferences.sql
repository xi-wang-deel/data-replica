-- stg_deel_public__compliance_email_notification_preferences

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as compliance_email_notification_preference_id,
        profile_id,
        organization_id,

        notification_group_key,
        notification_format,

        iff(array_size(options:"categories") = 0, null, array_to_string(array_sort(options:"categories"), ', ')) as compliance_categories,
        iff(array_size(options:"countries") = 0, null, array_to_string(array_sort(options:"countries"), ', ')) as countries,
        iff(array_size(options:"frequency") = 0, null, array_to_string(array_sort(options:"frequency"), ', ')) as frequency,

        not email_disabled as is_subscribed,

        created_at,
        updated_at

    from {{ source('deel_public', 'compliance_email_notification_preferences') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('organization_id') }}
        and {{ filter_out_test_profile_id('profile_id') }}

)

select *
from final
