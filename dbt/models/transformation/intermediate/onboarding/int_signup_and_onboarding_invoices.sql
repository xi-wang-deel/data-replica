-- int_signup_and_onboarding_invoices.sql

{{ config(
    materialized = 'table',
    schema = 'onboarding',
    unique_key = ['profile_id'],
    tags = ['hourly', 'product']
) }}

with profile as (
    select *
    from {{ ref('stg_deel_public__profile') }}
),

int_transactions as (
    select *
    from {{ ref('int_transactions') }}
),

client_invoices as (
    select
        profile.profile_id as profile_id,
        min(int_transactions.created_at)::timestamp_ntz as first_invoice_paid_at
    from profile
        inner join int_transactions
            on profile.profile_id = int_transactions.profile_id
    where profile.profile_type = 'client'
    group by 1

),

contractor_invoices as (
    select
        profile.profile_id as profile_id,
        min(int_transactions.created_at)::timestamp_ntz as first_invoice_paid_at
    from profile
        inner join int_transactions
            on profile.profile_id = int_transactions.profile_id
    where
        profile.profile_type = 'contractor'
        and int_transactions.transaction_type = 'pay_in'
    group by 1
),

eor_invoices as (
    select
        profile.profile_id as profile_id,
        min(int_transactions.created_at) as first_invoice_paid_at
    from {{ ref('int_contracts') }} as int_contracts
        inner join {{ ref('int_eor_contracts') }} as eor_contracts
            on int_contracts.contract_id = eor_contracts.eor_contract_id
        inner join profile
            on eor_contracts.worker_profile_id = profile.profile_id
        inner join int_transactions
            on int_contracts.contract_id = int_transactions.contract_id
    where
        int_contracts.contract_type = 'eor'
        and int_transactions.transaction_type = 'pay_out'
        -- excluding single profile that has both contractor and eor contract
        and profile.profile_id != 298326
    group by 1
),

hris_invoices as (
    select
        profile.profile_id as profile_id,
        min(all_contracts.activated_at) as first_invoice_paid_at
    from {{ ref('int_contract_activity_daily') }} as all_contracts
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on all_contracts.worker_profile_id = profile.profile_id
    where
        all_contracts.contract_type_main = 'hris'
        and all_contracts.is_effective = true
        and all_contracts.deactivated_at is not null
        and all_contracts.is_active_on_date = true
    group by 1
),

gp_invoices as (
    select
        profile.profile_id as profile_id,
        min(all_contracts.activated_at) as first_invoice_paid_at
    from {{ ref('int_contract_activity_daily') }} as all_contracts
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on all_contracts.worker_profile_id = profile.profile_id
    where
        all_contracts.contract_type_main = 'gp'
        and all_contracts.is_effective = true
        and all_contracts.deactivated_at is not null
        and all_contracts.is_active_on_date = true
    group by 1
),

final as (
    select
        profile_id,
        'client' as type,
        first_invoice_paid_at
    from client_invoices
    union all
    select
        profile_id,
        'contractor' as type,
        first_invoice_paid_at
    from contractor_invoices
    union all
    select
        profile_id,
        'eor' as type,
        first_invoice_paid_at
    from eor_invoices
    union all
    select
        profile_id,
        'hris' as type,
        first_invoice_paid_at
    from hris_invoices
    union all
    select
        profile_id,
        'global_payroll' as type,
        first_invoice_paid_at
    from gp_invoices
)

select *
from final
-- temp fix: one profile_id returns two types, taking the first one
qualify row_number() over (partition by profile_id order by first_invoice_paid_at) = 1
