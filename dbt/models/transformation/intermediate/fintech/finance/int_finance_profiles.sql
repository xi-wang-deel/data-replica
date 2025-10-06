-- int_finance_profiles

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'transaction_id',
    tags = ['hourly']
  )
}}

with int_transactions as (
    select *
    from {{ ref('int_transactions') }}
),

int_profile as (
    select *
    from {{ ref('int_profile') }}
),

int_contract_activity_daily as (
    select *
    from {{ ref('int_contract_activity_daily') }}
),

int_finance_contracts as (
    select *
    from {{ ref('int_finance_contracts') }}
),

contractor_profiles__profiles_with_balance_positive as ( /* profiles with at least one transaction with amount <> 0 */
    select distinct profile_id
    from int_transactions
    where abs(amount) > 0
),

contractor_profiles__base as ( /* list all profiles with an IC contract */
    select
        contracts.worker_profile_id as contractor_profile_id,
        contracts.worker_email,
        contractors_client.client_profile_id

    from int_contract_activity_daily as contracts
        left join int_finance_contracts as contractors_client
            on contracts.worker_profile_id = contractors_client.client_profile_id
    where
        contracts.contract_type_main = 'ic'
        and contracts.is_active_on_date = true
        and contracts.contract_id > 0
        and not (contracts.worker_email = 'employ@deel.com')
),

contractor_profiles__standard_contracts as ( /* list profiles with an IC contract and are not clients */
    select
        contractor_profile_id,
        max(client_profile_id) is not null as is_contractor_client,
        true as is_ic_profile_with_ic_contract

    from contractor_profiles__base
    group by all
    having
        is_contractor_client = false
),

contractor_profiles__to_exclude__client_contractors as ( /* IC contract & client */
    select
        contractor_profile_id,
        max(client_profile_id) is not null as is_contractor_client

    from contractor_profiles__base
    group by all
    having
        is_contractor_client = true
),

contractor_profiles_joined as (
    select distinct
        ip.profile_id,
        case
            when ip.profile_id in (35933, 35470, 48207, 43588, 47046) then 'partner'
            when ip.profile_id in (435992, 1045097, 874743, 875299, 853583, 873969, 853464, 56741) then 'contractor' -- these profiles are contractors, but never had an is_active_on_date = true
            when ip.profile_id in (524452) then 'contractor' -- these contractors don't have a linked contract because the contract was transferred to diff profile (same person)
            when sc.is_ic_profile_with_ic_contract then 'contractor'
            else 'others'
        end as adjusted_profile_type
    from int_profile as ip
        left join contractor_profiles__standard_contracts as sc
            on ip.profile_id = sc.contractor_profile_id
    where
        ip.profile_type = 'contractor'
        and ip.profile_category = 'worker'
        and ip.email not in ('employ@deel.com', 'employ+1@deel.com') /* this behaves like a client */
        and exists ( /* keep only profiles with transactions in fact_transactions */
            select 1
            from contractor_profiles__profiles_with_balance_positive as bp
            where bp.profile_id = ip.profile_id
        )
        and not exists ( /* exclude profiles that are both client and contractors */
            select 1
            from contractor_profiles__to_exclude__client_contractors as cp
            where cp.contractor_profile_id = ip.profile_id
        )
),

final as (
    select
        -- IDs
        ip.profile_id,
        ip.user_id,
        ip.team_id,
        ip.current_legal_entity_id,
        ip.last_organization_id,

        -- Strings
        ip.profile_type,
        p.adjusted_profile_type,
        ip.profile_category,
        ip.country,
        ip.kyc

    from int_profile as ip
        left join contractor_profiles_joined as p
            on ip.profile_id = p.profile_id
)

select *
from final
