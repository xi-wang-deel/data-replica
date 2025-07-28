-- int_deel_it_accounts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_accounts as (

    select
        id,
        created_date,
        organization_name,
        admin_panel_url,
        account_owner_id,
        territory,
        company_size_segment,
        company_headcount_salesforce,
        company_headcount_linkedin,
        industry_l1,
        onboarding_status,
        onboarding_call_completed_date,
        onboarding_admin_completed_date,
        days_since_onboarded,
        classification,
        record_type_id,
        is_deleted,
        case
            when record_type_id = '0128d000000xjU2AAI' then 'customer'
            when record_type_id = '0128d000000xkCJAAY' then 'partner'
        end as account_record_type,
        record_type_id = '0128d000000xjU2AAI' as is_customer,
        record_type_id = '0128d000000xkCJAAY' as is_partner,
        pipeline_stage,
        locations,
        domain,
        row_number() over (
            partition by
                coalesce(
                    organization_id_uuid,
                    cast(organization_id_deprecated as string)
                )
            order by
                onboarding_admin_completed_date desc,
                created_date desc
        ) as idx_org_linked_reverse_seq,
        onboarding_specialist_owner_id,
        customer_success_owner_id,
        account_executive_owner_id,
        cognism_id,
        handover_date
    from {{ ref('stg_hofy_s3__salesforce_accounts') }}
    where not is_deleted

),

acquisition_channels as (

    select
        account_id,
        customer_acquisition_channel_l1
    from {{ ref('int_deel_it_accounts_acquisition_channel') }}

),

linkedin_industry as (

    select
        salesforce_id as account_id,
        industry_l1
    from {{ ref('stg_seeds__deel_it_linkedin_orgs') }}

),

org_id_map as (

    select
        account_id,
        organization_id
    from {{ ref('int_deel_it_organization_account_map') }}

),

size_segments as (

    select
        original_size,
        clean_size
    from {{ ref('stg_seeds__deel_it_organization_size_remap') }}

),

users as (

    select
        id as user_id,
        name as user_name
    from {{ ref('stg_hofy_s3__salesforce_users') }}

),

final as (

    select
        raw_accounts.id,
        raw_accounts.created_date,
        org_id_map.organization_id,
        raw_accounts.organization_name,
        raw_accounts.admin_panel_url,
        account_owners.user_name as account_owner_name,
        raw_accounts.territory,
        coalesce(
            size_segments.clean_size,
            raw_accounts.company_size_segment
        ) as company_size_segment,
        raw_accounts.company_headcount_salesforce,
        raw_accounts.company_headcount_linkedin,
        raw_accounts.onboarding_status,
        raw_accounts.onboarding_call_completed_date,
        raw_accounts.onboarding_admin_completed_date,
        raw_accounts.days_since_onboarded,
        raw_accounts.classification,
        raw_accounts.record_type_id,
        raw_accounts.is_deleted,
        raw_accounts.account_record_type,
        raw_accounts.is_customer,
        raw_accounts.is_partner,
        raw_accounts.pipeline_stage,
        raw_accounts.locations,
        raw_accounts.domain,
        raw_accounts.cognism_id,
        raw_accounts.idx_org_linked_reverse_seq,
        acquisition_channels.customer_acquisition_channel_l1,
        coalesce(
            raw_accounts.industry_l1,
            linkedin_industry.industry_l1,
            'Not Mapped'
        ) as industry_l1,
        case
            when raw_accounts.industry_l1 is not null then 'account.industry'
            when linkedin_industry.industry_l1 is not null then 'seed'
        end as industry_l1_source,
        onb_specialist.user_name as onboarding_specialist_owner,
        cx_owners.user_name as customer_success_owner,
        ae_owners.user_name as account_executive_owner,
        raw_accounts.handover_date
    from raw_accounts
        left join acquisition_channels
            on raw_accounts.id = acquisition_channels.account_id
        left join linkedin_industry
            on raw_accounts.id = linkedin_industry.account_id
        left join org_id_map
            on raw_accounts.id = org_id_map.account_id
        left join size_segments
            on raw_accounts.company_size_segment = size_segments.original_size
        left join users as account_owners
            on raw_accounts.account_owner_id = account_owners.user_id
        left join users as onb_specialist
            on raw_accounts.onboarding_specialist_owner_id = onb_specialist.user_id
        left join users as cx_owners
            on raw_accounts.customer_success_owner_id = cx_owners.user_id
        left join users as ae_owners
            on raw_accounts.account_executive_owner_id = ae_owners.user_id
    where raw_accounts.idx_org_linked_reverse_seq = 1

)

select *
from final
