-- int_looker_user_role_price.sql

{{
  config(
    materialized = 'view',
    schema = 'data_internal',
    tags = ['daily']
  )
}}

with looker_roles as (
    select *
    from {{ ref('stg_looker_deel__role') }}
),

looker_user_roles as (
    select *
    from {{ ref('stg_looker_deel__user_role') }}
),

looker_user_credential_embed as (
    select *
    from {{ ref('stg_looker_deel__user_credential_embed') }}
),

highest_value_role as ( -- bring in pricing info per role and qualify for ONLY the highest priced role per user
    select
        ur.user_id,
        ur.role_id,
        r.role_name as highest_value_role_name,
        r.role_billing_group as highest_value_role_billing_group,
        r.role_price as highest_value_role_price
    from looker_user_roles as ur
        left join looker_roles as r
            on ur.role_id = r.role_id
    qualify row_number() over (partition by ur.user_id order by r.role_price desc nulls last) = 1
),

final as ( -- bring in coalesce for embedded users
    select
        {{ dbt_utils.generate_surrogate_key(['ur.user_id', 'ur.role_id']) }} as unique_key,
        ur.user_id,
        ur.role_id,
        ur.highest_value_role_name,
        ur.highest_value_role_billing_group,
        ur.highest_value_role_price
    from highest_value_role as ur
        left join looker_user_credential_embed as luce
            on ur.user_id = luce.user_id
)

select *
from final
