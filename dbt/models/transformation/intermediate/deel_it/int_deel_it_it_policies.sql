-- int_deel_it_it_policies

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_it_policies as (

    select
        id as policy_id,
        is_default,
        organization_id
    from {{ ref('stg_deel_it_public__it_policies') }}

),

raw_users as (

    select
        id as user_id,
        organization_id,
        it_policy_id
    from {{ ref('stg_deel_it_public__users') }}
    where organization_id is not null

),

user_policy_details as (

    select
        users.organization_id,
        users.user_id,
        policies.is_default
    from raw_users as users
        left join raw_it_policies as policies
            on users.it_policy_id = policies.policy_id

),

final as (

    select
        organization_id,
        count(distinct case when is_default = true then user_id end) as num_users_on_free_policy,
        count(distinct case when is_default = false then user_id end) as num_users_on_paid_policy
    from user_policy_details
    group by organization_id

)

select * from final
