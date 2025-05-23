-- dim_signup_and_onboarding_organizations.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'organization_id',
    tags = ['hourly', 'product', 'onboarding']
) }}

with account_prospects as (
    select
        account_id,
        least_ignore_nulls(lead_created_at, contact_created_at, opportunity_created_at) as first_prospect_created_at
    from {{ ref('int_salesforce_prospects') }}
),

first_account_assignation as (
    select
        account_id,
        min(partition_date) as first_account_date
    from {{ ref('int_salesforce_accounts_daily') }}
    where account_owner_id is not null
    group by 1
),

sales_signup_orgs as (
-- in this cte we get all the accounts that had a prospect attached to them before they finished onboarding
    select distinct bas.organization_id
    from
        account_prospects as acc
        inner join {{ ref('base_organization') }} as bas
            on acc.account_id = bas.account_id
        inner join {{ ref('int_organization_onboarding_pivoted') }} as piv
            on
                bas.organization_id = piv.organization_id
                and
                acc.first_prospect_created_at < coalesce(piv.setup_basic_completed_at, current_date)
),

no_owner_accounts as (
-- in this cte we get all the accounts that had an account owner before they finished onboarding
    select distinct bas.organization_id
    from
        first_account_assignation as fa
        inner join {{ ref('base_organization') }} as bas
            on fa.account_id = bas.account_id
        inner join {{ ref('int_organization_onboarding_pivoted') }} as piv
            on
                bas.organization_id = piv.organization_id
                and
                fa.first_account_date < coalesce(piv.setup_basic_completed_at, current_date)
),

product_interest as (
    select
        organization_id,
        listagg(product_name, ', ') as interest_products
    from {{ ref('stg_deel_public__organization_products_of_interests') }}
    where product_name <> 'DEEL_HR'
    group by 1
),

-- Fix for DR-24573
orgs_to_exclude as (
    select org.organization_id
    from {{ ref('stg_deel_public__organizations') }} as org
        inner join {{ ref('stg_deel_onboarding__entities') }} as e1
            on org.organization_id = e1.external_id and e1.type = 'ORGANIZATION'
        inner join {{ ref('stg_deel_onboarding__active_products') }} as ap
            on e1.entity_id = ap.entity_id
        inner join {{ ref('stg_deel_onboarding__products') }} as p
            on ap.product_id = p.product_id and p.product_slug <> 'hris_activation_list'
    group by all
    having count(distinct ap.product_id) > 1
),

final as (
    select
        onb.organization_id,
        onb.organization_created_at,
        onb.profile_type,
        onb.signup_completed_at,
        onb.first_paid_invoice_at,
        onb.setup_basic_completed_at,
        onb.hris_activation_list_completed_at,
        onb.is_setup_basic_completed,
        onb.is_hris_activation_list_completed,
        onb.basic_create_client_account_step_at,
        onb.first_user_verified_step_at,
        onb.first_team_created_step_at,
        onb.basic_company_details_step_at,
        onb.first_profile_completed_step_at,
        onb.basic_add_people_step_at,
        onb.basic_setup_payment_step_at,
        onb.first_personal_details_completed_step_at,
        onb.hris_activation_setup_time_off_step_at,
        onb.hris_activation_add_more_people_step_at,
        onb.hris_activation_create_workflow_step_at,
        onb.hris_activation_customize_worker_data_step_at,
        onb.is_basic_create_client_account_step_completed,
        onb.is_first_user_verified_step_completed,
        onb.is_first_team_created_step_completed,
        onb.is_basic_company_details_step_completed,
        onb.is_first_profile_completed_step_completed,
        onb.is_basic_add_people_step_completed,
        onb.is_basic_setup_payment_step_completed,
        onb.is_first_personal_details_completed_step_completed,
        onb.is_hris_activation_setup_time_off_step_completed,
        onb.is_hris_activation_add_more_people_step_completed,
        onb.is_hris_activation_create_workflow_step_completed,
        onb.is_hris_activation_customize_worker_data_step_completed,
        onb.minutes_in_onboarding,
        onb.is_activated_30days_after_onboarding,
        onb.is_activated_60days_after_onboarding,
        po.has_perfect_onboarding,
        po.has_support_ticket,
        po.has_bad_csat_review,
        po.has_risk,
        po.has_escalation,
        po.has_contact_support,

        -- the following fields are used to check if the organization onboarded with no prospects, no account_owner or both (self serve)
        sso.organization_id is null as is_no_prospect_onboarding,
        noa.organization_id is null as is_no_account_owner_onboarding,
        iff(sso.organization_id is null or noa.organization_id is null, true, false) as is_no_prospect_no_owner_onboarding,
        pi.interest_products,
        pi.interest_products in ('EMPLOYER_OF_RECORD', 'CONTRACTOR_MANAGEMENT') as is_eor_ic_onboarding,

        -- these dimensions are for AB testing, will get deleted
        case
            when
                onb.organization_id in (select ox.organization_id from orgs_to_exclude as ox) and onb.organization_created_at < '2025-05-23'
                then false
            when is_eor_ic_onboarding and onb.organization_created_at > '2025-04-29' and org.salesforce_lead_id is null then true
            when is_eor_ic_onboarding and onb.organization_created_at > '2025-05-12' then true
            else false
        end as is_part_of_ab_test,
        iff((onb.organization_id % 100) + 1 <= 50, 'test', 'control') as ab_test_group

    from
        {{ ref('int_organization_onboarding_pivoted') }} as onb
        left join {{ ref('int_organization_perfect_onboarding') }} as po
            on onb.organization_id = po.organization_id
        left join {{ ref('stg_deel_public__organizations') }} as org
            on onb.organization_id = org.organization_id
        left join sales_signup_orgs as sso
            on onb.organization_id = sso.organization_id
        left join no_owner_accounts as noa
            on onb.organization_id = noa.organization_id
        left join product_interest as pi
            on onb.organization_id = pi.organization_id
)

select *
from final
