-- int_client_profile_to_contract_mapping

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['bi_daily', 'core']
) }}

-- Mapping gp contracts to gp client agreement in order to get the client profiles for gp contracts
with gp_client_profiles as (
    select distinct
        p.*,
        c1.contract_id,
        c1.contract_type_main,
        p2.profile_id as legal_client_profile_id
    from {{ ref('stg_deel_public__contract') }} as c1
        left join {{ ref('stg_deel_public__contract') }} as c2
            on c1.client_legal_entity_id = c2.client_legal_entity_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on c2.client_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__profile') }} as p2
            on c1.client_profile_id = p2.profile_id
    where
        c1.contract_type = 'global_payroll'
        and c2.contract_type = 'gp_client_agreement'
        and p.profile_type = 'client'
    qualify row_number() over (partition by c1.contract_id order by c2.created_at desc) = 1
),

shield_client_profiles as (
    select
        p.*,
        c1.contract_id,
        c1.contract_type_main,
        p2.profile_id as legal_client_profile_id
    from {{ ref('stg_deel_public__contract') }} as c1
        left join {{ ref('int_contract_msa') }} as c2
            on c1.contract_id = c2.contract_id
        left join {{ ref('stg_deel_public__contract') }} as c3
            on c2.msa_contract_id = c3.contract_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on c3.client_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__profile') }} as p2
            on c1.client_profile_id = p2.profile_id
    where
        c1.contract_type_main = 'ic'
        and c3.contract_type = 'shield_msa'
        and p.profile_type = 'client'
),

other_client_profiles as (
    select distinct
        p.*,
        c.contract_id,
        c.contract_type_main,
        c.client_profile_id as legal_client_profile_id
    from {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__profile') }} as p
            on c.client_profile_id = p.profile_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield_contracts
            on c.contract_id = shield_contracts.contract_id
    where
        p.profile_type = 'client'
        and c.contract_type not in ('global_payroll', 'gp_client_agreement', 'shield_msa')
        and shield_contracts.contract_id is null

),

email_onboarded as (
    select
        profile_id,
        max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_at end) as email_onboarded_at
    from {{ ref('int_signup_and_onboarding') }}
    where
        current_step_completed_at is not null
    group by 1
),

-- merging all worker profiles
all_client_profiles as (
    select *
    from other_client_profiles
    union all
    select *
    from gp_client_profiles
    union all
    select *
    from shield_client_profiles
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['legal_client_profile_id', 'contract_id']) }} as unique_key,
        p.*,
        eo.email_onboarded_at
    from all_client_profiles as p
        left join email_onboarded as eo
            on p.profile_id = eo.profile_id
)

select *
from final
