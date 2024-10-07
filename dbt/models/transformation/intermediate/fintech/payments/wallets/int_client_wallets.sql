-- int_client_wallets

{{
  config(
    materialized = 'table',
    unique_key = 'legal_entity_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with us_contractor_clients as (
    select distinct le.legal_entity_id
    from {{ ref('stg_deel_public__legal_entities') }} as le
        inner join {{ ref('stg_deel_public__contract') }} as c
            on le.legal_entity_id = c.client_legal_entity_id
        inner join {{ ref('int_profile') }} as p
            on c.contractor_profile_id = p.profile_id
        inner join {{ ref('stg_deel_public__cdd1_screenings') }} as cs
            on le.organization_id = cs.organization_id
    where
        le.is_peo = false
        and c.contract_type in (
            'milestones',
            'time_based',
            'ongoing_time_based',
            'pay_as_you_go_time_based',
            'payg_milestones',
            'payg_tasks'
        )
        and c.status in (
            'in_progress',
            'processing_payment',
            'waiting_for_client_payment'
        )
        and p.country = 'US'
        and p.company_country = 'US'
        and le.legal_entity_country = 'US'
        and cs.organization_id = le.organization_id
        and le.email is not null
        and le.legal_entity_id != 886 /* Filter out Deel Inc */
),

final as (
    select
        -- IDs
        account.provider_wallet_id,
        account.legal_entity_id,
        -- Strings
        account.provider,
        case
            when account.status = 'ACTION_REQUIRED' and account.provider_account_id is not null
                then coalesce(account.status_reason_data['account']['stage'], account.status::text)
            else account.status::text
        end as status_or_stage,
        -- Booleans
        cwtnc.terms_and_condition_accepted_at is not null as has_accepted_tnc,
        -- Integers
        -- Timestamps
        account.created_at as wallet_created_at,
        cwtnc.terms_and_condition_accepted_at
    from {{ ref('stg_deel_fin_account_factory__accounts') }} as account
        inner join us_contractor_clients as clients
            on account.legal_entity_id = clients.legal_entity_id
        left join {{ ref('stg_deel_client_payments__client_wallet_terms_and_conditions') }} as cwtnc
            on account.legal_entity_id = cwtnc.legal_entity_id
    where account.account_type = 'BUSINESS_CONTRACTOR'
)

select *
from final
