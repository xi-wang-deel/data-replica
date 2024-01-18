-- fincrime_organization_risk_scoring_features.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['daily']
) }}



with dim_org_info as (
    select
        organization_id,
        csm_id is not null as has_csm,
        industry,
        array_size(strtok_to_array(organization_admin_emails, ',')) as number_of_admins,
        array_size(strtok_to_array(team_manager_emails, ',')) as number_of_teams,
        has_early_invoice_processing
    from
        {{ ref('dim_organization') }}
),

other_org_info as (
    select
        o.id as organization_id,
        o.headquarters_country,
        o.screening_status,
        dc.rating as country_risk_rating
    from
        {{ source('deel_public', 'organizations') }} as o
        left join {{ ref('dim_country') }} as dc
            on o.headquarters_country = dc.alpha_2
),

blocked_admin_info as (
    select
        o.organization_id,
        max(u.is_blocked) as is_admin_blocked,
        max(u.created_at) as latest_admin_profile_created_at
    from
        {{ ref('dim_organization') }} as o
        left join {{ ref('dim_profile') }} as p
            on o.organization_admin_emails = p.email
        left join {{ ref('dim_user') }} as u
            on p.user_id = u.user_id
    group by
        o.organization_id
),

blocked_ic_info as (
    select
        o.organization_id,
        sum(case when u.is_blocked = true then 1 else 0 end) as number_of_blocked_ic
    from
        {{ ref('dim_organization') }} as o
        left join
            {{ ref('base_profile_organization_contract_mapping') }} as mp
            on o.organization_id = mp.organization_id
        left join
            {{ ref('dim_profile') }} as p
            on mp.profile_id = p.profile_id
        left join
            {{ ref('dim_user') }} as u
            on p.user_id = u.user_id
    where
        mp.profile_type = 'contractor'
    group by
        o.organization_id
),

salseforce_info as (
    select
        try_to_numeric(organization_id) as organization_id, -- has non numeric values like 'Deel'
        case
            when account_csm_segment = 'Tier 1' then 1
            when account_csm_segment = 'Tier 2' then 2
            when account_csm_segment = 'Tier 3' then 3
            when startswith(account_csm_segment, 'Tier 4') then 4
            when account_csm_segment = 'Tier 5' then 5
        end as salesforce_company_tier,
        coalesce(account_onboarding_manager_id is not null, false) as has_account_onboarding_manager,
        coalesce(account_owner_id is not null, false) as has_account_owner,
        account_company_size,
        true as has_salesforce_account -- apply if null false
    from
        {{ ref('stg_salesforce_deel__accounts') }}
    where
        organization_id is not null
),

edd1_info as (
    select
        last_organization_id as organization_id,
        status as edd1_review_status,
        case when status = 'rejected' then comment end as edd1_reject_reason,
        coalesce(company_linkedin_url is not null, false) as company_linkedin_url_provided,
        coalesce(personal_linkedin_url is not null, false) as personal_linkedin_url_provided,
        coalesce(company_website_url is not null, false) as company_website_url_provided,
        row_number() over (partition by last_organization_id order by date_of_screening desc) as row_num
    from
        {{ ref('fact_edd1_screenings') }}
    qualify row_num = 1
),

edd2_info as (
    select
        organization_id,
        status as edd2_review_status,
        case when status = 'rejected' then comment end as edd2_reject_reason,
        row_number() over (partition by organization_id order by createdat desc) as row_num
    from
        {{ source('deel_public', 'edd2screenings') }}
    qualify row_num = 1
),

revenue_info as (
    select
        organization_id,
        arr_in_usd
    from {{ ref('int_organization_revenues_monthly') }}
    where is_latest_month = true
),

contract_info as (
    select
        mp.organization_id,
        count(c.status) as total_number_of_contracts,
        sum(case when c.status = 'in_progress' then 1 else 0 end) as number_of_active_contracts,
        sum(case when c.status in ('user_cancelled', 'cancelled', 'rejected') then 1 else 0 end) as number_of_aborted_contracts,
        case
            when count(c.status) > 0
                then -- To avoid division by 0
                    sum(case when c.status = 'in_progress' then 1 else 0 end) / count(c.status)
            else 0
        end as rate_of_eor_contracts,
        case
            when count(c.status) > 0
                then -- To avoid division by 0
                    sum(case when c.description is null then 1 else 0 end) / count(c.status)
            else 0
        end as rate_of_null_scopes,
        case
            when count(c.status) > 0
                then -- To avoid division by 0
                    sum(case when c.payment_cycle_status = 'overdue' then 1 else 0 end) / count(c.status)
            else 0
        end as rate_of_overdue_payment_cycles
        -- c.payment_cycle_scale
    from
        {{ ref('base_profile_organization_contract_mapping') }} as mp
        left join {{ ref('int_contracts') }} as c
            on mp.contract_id = c.contract_id
    group by mp.organization_id
),

legal_entity_info as (
    select
        organization_id,
        count(*) as number_of_linked_legal_entities
    from
        {{ ref('dim_legal_entity') }}
    group by organization_id
)

select
    do.organization_id,
    do.number_of_admins,
    do.number_of_teams,
    do.has_early_invoice_processing,
    do.has_csm,
    do.industry,
    oo.headquarters_country,
    oo.country_risk_rating,
    oo.screening_status,
    ba.is_admin_blocked,
    ba.latest_admin_profile_created_at,
    coalesce(bc.number_of_blocked_ic, 0) as number_of_blocked_ic,
    sf.salesforce_company_tier,
    sf.has_account_onboarding_manager,
    sf.has_account_owner,
    sf.account_company_size,
    coalesce(sf.has_salesforce_account, false) as has_salesforce_account,
    edd1.edd1_review_status,
    edd1.edd1_reject_reason,
    edd1.company_linkedin_url_provided,
    edd1.personal_linkedin_url_provided,
    edd1.company_website_url_provided,
    edd2.edd2_review_status,
    edd2.edd2_reject_reason,
    ri.arr_in_usd,
    coalesce(co.total_number_of_contracts, 0) as total_number_of_contracts,
    coalesce(co.number_of_active_contracts, 0) as number_of_active_contracts,
    coalesce(co.number_of_aborted_contracts, 0) as number_of_aborted_contracts,
    co.rate_of_eor_contracts,
    co.rate_of_null_scopes,
    co.rate_of_overdue_payment_cycles,
    coalesce(le.number_of_linked_legal_entities, 0) as number_of_linked_legal_entities
from
    dim_org_info as do
    left join other_org_info as oo
        on do.organization_id = oo.organization_id
    left join blocked_admin_info as ba
        on do.organization_id = ba.organization_id
    left join blocked_ic_info as bc
        on do.organization_id = bc.organization_id
    left join salseforce_info as sf
        on do.organization_id = sf.organization_id
    left join edd1_info as edd1
        on do.organization_id = edd1.organization_id
    left join edd2_info as edd2
        on do.organization_id = edd2.organization_id
    left join revenue_info as ri
        on do.organization_id = ri.organization_id
    left join contract_info as co
        on do.organization_id = co.organization_id
    left join legal_entity_info as le
        on do.organization_id = le.organization_id
