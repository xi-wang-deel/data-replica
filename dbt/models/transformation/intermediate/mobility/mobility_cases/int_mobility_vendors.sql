-- int_mobility_vendors

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'vendor_id',
    tags = ['daily', 'mobility']
  )
}}

with vendors as (
    select * from {{ ref('stg_deel_mobility_stream__vendors') }}
),

profiles as (
    select * from {{ ref('int_profile') }}
    where profile_type = 'immigration_vendor'
),

final as (
    select
        v.vendor_id,
        v.name as vendor_name,
        v.organization_id,
        iff(p.user_id is not null, 'onboarded', 'invited') as onboarding_status,
        v.created_at as vendor_created_at,
        v.updated_at as vendor_updated_at,
        p.last_login as vendor_last_login

    from vendors as v
        left join profiles as p
            on v.organization_id = p.last_organization_id
)

select * from final
