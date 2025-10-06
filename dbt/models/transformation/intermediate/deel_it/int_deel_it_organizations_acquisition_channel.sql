-- int_deel_it_organizations_acquisition_channel

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with accounts as (

    select
        id,
        organization_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_accounts') }}
    where
        is_customer
        and idx_org_linked_reverse_seq = 1

),

api_partners as (

    select
        id as organization_id,
        'Partner (API)' as customer_acquisition_channel_l1
    from {{ ref('stg_deel_it_public__organizations') }}
    where organization_type = 'partner'

),

organizations as (

    select
        id,
        customer_since,
        is_self_sign_up,
        partner_organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

platform_tier_configs as (

    select
        organization_id,
        platform_tier,
        manager_only_organization_enabled,
        auto_approval_enabled
    from {{ ref('stg_deel_it_public__platform_tier_configs') }}

),

final as (

    select
        organizations.id as organization_id,
        case
            when
                organizations.is_self_sign_up = true
                or platform_tier_configs.platform_tier in (
                    'org_based_free',
                    'org_based_trial'
                )
                then 'Inbound'
            else
                coalesce(
                    api_partners.customer_acquisition_channel_l1,
                    accounts.customer_acquisition_channel_l1,
                    'Unknown (Not in Hofy Salesforce)'
                )
        end as customer_acquisition_channel_l1
    from organizations
        left join accounts as accounts
            on organizations.id = accounts.organization_id
        left join api_partners
            on
                organizations.partner_organization_id
                = api_partners.organization_id
        left join platform_tier_configs
            on organizations.id = platform_tier_configs.organization_id

)

select *
from final
