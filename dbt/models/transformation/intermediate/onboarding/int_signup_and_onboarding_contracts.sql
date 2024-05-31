-- int_signup_and_onboarding_steps_contracts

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

int_contracts as (
    select *
    from {{ ref('int_contracts') }}
),

client_contracts as (
    select
        profile.profile_id,
        profile.profile_type,
        int_contracts.effective_date,
        int_contracts.client_signed_at,
        int_contracts.worker_signed_at as contractor_signed_at,
        int_contracts.created_at as contract_created_at,
        int_contracts.updated_at,
        int_contracts.status
    from profile
        inner join int_contracts
            on profile.profile_id = int_contracts.client_profile_id
    where profile.profile_type = 'client'
    qualify row_number() over (partition by profile.profile_id order by int_contracts.created_at asc) = 1
),

contractor_contracts as (
    select
        profile.profile_id,
        profile.profile_type,
        int_contracts.effective_date,
        int_contracts.client_signed_at,
        int_contracts.worker_signed_at as contractor_signed_at,
        int_contracts.created_at as contract_created_at,
        int_contracts.updated_at,
        int_contracts.status
    from profile
        inner join int_contracts
            on
                profile.profile_id = int_contracts.client_profile_id
                and profile.is_employee = 'false'
    where profile.profile_type = 'contractor'
    qualify row_number() over (partition by profile.profile_id order by int_contracts.created_at asc) = 1
),

eor_contracts as (
    select
        profile.profile_id,
        profile.profile_type,
        int_contracts.effective_date,
        int_contracts.client_signed_at,
        int_contracts.worker_signed_at as contractor_signed_at,
        int_contracts.created_at as contract_created_at,
        int_contracts.updated_at,
        int_contracts.status
    from profile
        inner join int_contracts
            on
                profile.profile_id = int_contracts.client_profile_id
                and profile.is_employee = 'true'
    where profile.profile_type = 'contractor'
    qualify row_number() over (partition by profile.profile_id order by int_contracts.created_at asc) = 1
),

final as (
    select * from client_contracts
    union all
    select * from contractor_contracts
    union all
    select * from eor_contracts
)

select * from final
