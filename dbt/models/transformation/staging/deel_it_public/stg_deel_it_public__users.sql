-- stg_deel_it_public__users

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        first_name,
        last_name,
        first_name || ' ' || last_name as user_name,
        starts_on as employee_start_date,
        address_id,
        created_at,
        cast(created_at as date) as created_date,
        active_at,
        is_offboarded,
        offboarded_at,
        organization_id,
        identity_id,
        deel_profile_uuid,
        deel_hris_profile_uuid,
        email_target,
        zendesk_id,
        it_policy_id,
        roles,
        cast(first_login as timestamp) as first_login_at,
        cast(last_login as timestamp) as last_login_at,
        coalesce(first_login is not null, false) as has_logged_on,
        coalesce(cast(last_login as timestamp) > cast(first_login as timestamp), false) as has_logged_on_more_then_once
    from {{ source('deelit_public_stream', 'users') }}
    --Remove deleted rows
    where "_meta/op" != 'd'
)

select *
from final
