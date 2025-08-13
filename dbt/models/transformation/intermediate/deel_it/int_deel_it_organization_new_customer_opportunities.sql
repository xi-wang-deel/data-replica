-- int_deel_it_organization_new_customer_opportunities

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with salesforce_opportunities as (

    select
        organization_id,
        owner_id as opportunity_owner_id,
        hofy_opportunity_owner,
        final_deal_target_amount_gbp,
        referral_partner_account_id,
        referral_partner_organization_name,
        coalesce(
            contract_signed_date,
            case
                when is_closed_and_won
                    then close_date
            end
        ) as contract_signed_date,
        case
            when is_closed
                then close_date
        end as close_date
    from {{ ref('int_deel_it_opportunities') }}
    where
        idx_org_account_reverse_seq = 1
        and opportunity_type = 'New Customer'
        and organization_id is not null
-- isolate for the most recent new customer opportunity (0128d000000xkBQAAY)
-- excluding partner (0128d000000xkBaAAI) and customer upsell (0128d000000xkBVAAY)

),

final as (

    select
        organization_id,
        opportunity_owner_id,
        hofy_opportunity_owner,
        final_deal_target_amount_gbp,
        referral_partner_account_id,
        referral_partner_organization_name,
        contract_signed_date,
        close_date
    from salesforce_opportunities

)

select *
from final
