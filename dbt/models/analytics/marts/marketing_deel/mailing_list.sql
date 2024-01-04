{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with team_profile as (
    select
        profile_id,
        array_agg(distinct role)::text as all_roles
    from {{ ref('stg_deel_public__team_profiles') }}
    group by 1
),

profile as (
    select *
    from {{ ref('stg_deel_public__profile') }}
),

contract as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

eor_contract as (
    select distinct
        contract_id,
        employee_profile_id
    from {{ ref('stg_deel_public__eor_contracts') }}
),

unsubscribe_list as (
    select distinct email
    from {{ ref('unsubscribe_list') }}
),

salesforce_prospects as (
    select *
    from {{ ref('int_salesforce_prospects') }}
),

client_contract as (
    select
        contract.client_profile_id,
        max(case
            when contract.status in ('in_progress', 'processing_payment')
                then 1
        end) as is_active,
        max(case
            when contract.status in ('in_progress', 'completed', 'processing_payment')
                then 1
        end) as was_ever_active,
        max(case
            when contract.contract_type = 'eor' and contract.status in ('in_progress', 'processing_payment')
                then 1
        end) as eor_active,
        max(case
            when contract.contract_type = 'eor' and contract.status in ('in_progress', 'completed', 'processing_payment')
                then 1
        end) as eor_ever_active
    from contract

        inner join profile
            on contract.client_profile_id = profile.profile_id and profile.profile_type = 'client'

    group by 1
),

contractor_contract as (
    select
        contract.contractor_profile_id,
        max(case
            when contract.status in ('in_progress', 'processing_payment')
                then 1
        end) as is_active,
        max(case
            when contract.status in ('in_progress', 'completed', 'processing_payment')
                then 1
        end) as was_ever_active,
        max(case
            when
                (contract.contract_type = 'eor' or eor_contract.contract_id is not null)
                and contract.status in ('in_progress', 'processing_payment') then 1
        end) as eor_active,
        max(case
            when eor_contract.contract_id is not null and contract.status in ('in_progress', 'completed', 'processing_payment')
                then 1
        end) as eor_ever_active

    from contract

        left join eor_contract
            on contract.contractor_profile_id = eor_contract.employee_profile_id

        inner join profile
            on contract.contractor_profile_id = profile.profile_id and profile.profile_type = 'contractor'

    group by 1
),

invoice as (
    select distinct profile_id
    from {{ ref('stg_deel_public__invoice') }}
    where status = 'paid' and paid_at is not null
),

dim_country as (
    select
        alpha_2,
        name as country_name
    from {{ ref('dim_country') }}
),

organization as (
    select
        organization_id,
        industry,
        company_segment
    from {{ ref('dim_organization') }}
),

clients_contractors as (
    select
        profile.profile_id,
        profile.user_id,
        profile.email,
        profile.name,
        profile.first_name,
        case
            when
                (profile.profile_type = 'contractor' and profile.is_employee = true)
                or profile.profile_type in ('direct_employee', 'hris_direct_employee')
                then 'employee'
            else profile.profile_type
        end as profile_type,
        profile.timezone,
        team_profile.all_roles,
        profile.city,
        profile.country as country_code_iso2,
        profile.job_title,
        unsubscribe_list.email is not null as is_unsubscribed,
        profile.kyc as current_kyc,
        profile.last_login as last_login_time,
        profile.last_login > current_date - interval '1 month' as logged_in_last_month,
        coalesce(client_contract.is_active, contractor_contract.is_active, 0) = 1 as has_active_contract,
        coalesce(client_contract.was_ever_active, contractor_contract.was_ever_active, 0) = 1 as ever_had_active_contract,
        coalesce(client_contract.eor_active, contractor_contract.eor_active, 0) = 1 as has_active_eor,
        coalesce(client_contract.eor_ever_active, contractor_contract.eor_ever_active, 0) = 1 as ever_had_active_eor,
        invoice.profile_id is not null as ever_paid_invoice,
        organization.industry as organization_industry,
        organization.company_segment as organization_company_segment

    from profile

        left join team_profile
            on profile.profile_id = team_profile.profile_id

        left join client_contract
            on
                profile.profile_id = client_contract.client_profile_id
                and profile.profile_type = 'client'

        left join contractor_contract
            on
                profile.profile_id = contractor_contract.contractor_profile_id
                and profile.profile_type = 'contractor'

        left join unsubscribe_list on profile.email = unsubscribe_list.email

        left join invoice on profile.profile_id = invoice.profile_id

        left join organization on profile.last_organization_id = organization.organization_id

    where
        profile.has_company
        and not ({{ is_qq_email('profile.email') }} and not ever_paid_invoice)
),

leads as (
    select
        null as profile_id,
        null as user_id,
        salesforce_prospects.prospect_email,
        salesforce_prospects.prospect_name,
        split_part(salesforce_prospects.prospect_name, ' ', 1) as first_name,
        'prospect' as profile_type,
        null as timezone,
        null as all_roles,
        dim_country.alpha_2 as country_code_iso2,
        salesforce_prospects.prospect_title as job_title,
        null as city,
        false as is_unsubscribed,
        null as current_kyc,
        null as last_login_date,
        false as logged_in_last_month,
        false as has_active_contract,
        false as ever_had_active_contract,
        false as has_active_eor,
        false as ever_had_active_eor,
        false as ever_paid_invoice,
        null as organization_industry,
        null as organization_company_segment

    from salesforce_prospects

        left join dim_country
            on salesforce_prospects.prospect_country_name = dim_country.country_name

        left join profile
            on salesforce_prospects.prospect_email = profile.email

        left join unsubscribe_list
            on salesforce_prospects.prospect_email = unsubscribe_list.email

    where
        profile.email is null
        and unsubscribe_list.email is null
        and not {{ is_qq_email('profile.email') }}
),

unioned as (
    select *
    from clients_contractors
    union
    select *
    from leads
)

select
    {{ dbt_utils.generate_surrogate_key(['profile_id', 'email']) }} as profile_email_id,
    *
from unioned
