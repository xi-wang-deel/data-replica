-- deel_mobility_subscriptions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    enabled = false,
    tags = ['hourly']
  )
}}

with fee_discount as (
    select a.organization_id
    from
        {{ ref('stg_deel_public__entity_tags') }} a
        join {{ ref('stg_deel_public__tags') }} t
            on a.tag_id = t.id
    where
        t.name = 'visa management fee discount'
),

final as (
    select
        sub.subscription_id,
        sub.profile_id,
        sub.contract_oid,
        fc.contract_id,
        iff(fd.organization_id is null, true, false) as has_visa_management_fee_discount,
        sub.management_fee_amount,
        sub.management_fee_amount_usd,
        sub.management_fee_local_currency,
        sub.created_at,
        sub.updated_at
    from
        {{ ref('stg_deel_mobility__subscriptions') }} as sub
        left join {{ ref('stg_deel_public__contract') }} as fc
            on sub.contract_oid = fc.contract_oid
        left join {{ ref('base_team') }} as bt
            on fc.team_id = bt.team_id
        left join fee_discount as fd
            on bt.organization_id = fd.organization_id
)

select *
from
    final
