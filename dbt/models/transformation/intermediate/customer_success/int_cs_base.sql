-- int_cs_base.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with salesforce_users as (
    select
        user_id,
        region,
        sub_region,
        name,
        manager_name,
        email,
        title,
        cs_role,
        is_currently_active
    from {{ ref('int_salesforce_users') }}
),

employment_terms as (
    select
        hp.work_email,
        min(iet.start_date) as start_date,
        max(coalesce(iet.actual_end_date, '9999-12-31')) as actual_end_date

    from
        {{ ref('int_employment_terms') }} as iet
        inner join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on iet.hris_profile_id = hp.hris_profile_id

    where
        lower(iet.job_title) like '%customer%success%'

    group by 1
),

account_daily as (
    select
        ad.account_date_id,
        ad.account_id,
        ad.organization_id::string as organization_id,
        ad.account_csm_id,
        ad.account_owner_id,
        ad.partition_date
    from {{ ref('int_salesforce_accounts_daily') }} as ad
    where ad.organization_id is not null
),

gs_daily as (
    select
        partition_date,
        organization_id,
        slack_channel_id,
        csm_journey,
        csm_segment,
        hris_provider_main,
        hris_provider_other,
        contractor_eor_provider,
        global_payroll_provider_main,
        global_payroll_provider_other,
        domestic_payroll_provider_main,
        domestic_payroll_provider_other,
        applicant_tracking_provider,
        is_escalations_only,
        has_slack_channel,
        churned_reason,
        churned_sub_reason
    from {{ ref('int_gs_company_history') }}
),

opportunities as (
    select
        isod.partition_date,
        iso.account_id,
        count(isod.opportunity_id) as open_opportunities,
        count(distinct case
            when iso.has_dhr then isod.opportunity_id
        end) as hris_opportunities,
        count(distinct case
            when
                lower(iso.product_code_list) like '%ic%'
                or lower(iso.product_code_list) like '%eor%'
                or lower(iso.product_code_list) like '%shd%'
                then isod.opportunity_id
        end) as contractor_eor_opportunities,
        count(case
            when lower(iso.product_code_list) like '%gp%'
                then isod.opportunity_id
        end) as global_payroll_opportunities,
        count(case
            when lower(iso.product_code_list) like '%usp%'
                then isod.opportunity_id
        end) as domestic_payroll_opportunities
    from {{ ref('int_salesforce_opportunities_daily') }} as isod
        inner join {{ ref('int_salesforce_opportunities') }} as iso
            on
                isod.opportunity_id = iso.opportunity_id
                and iso.opportunity_created_at::date <= isod.partition_date
    where
        lower(isod.stage_name) not in ('closed lost', 'closed won', 'unqualified', 'won')
    group by 1, 2
),

final as (
    select
        -- pk
        ad.account_date_id,
        -- id's
        {{ dbt_utils.generate_surrogate_key(['ad.partition_date', 'ad.organization_id']) }} as date_org_id,
        ad.account_id,
        ad.organization_id,
        ad.account_csm_id,
        ad.account_owner_id,
        gsd.slack_channel_id,
        -- date
        ad.partition_date as reporting_date,
        csm_et.start_date as csm_start_date,
        iff(
            csm_et.actual_end_date = '9999-12-31',
            null,
            csm_et.actual_end_date
        ) as csm_actual_end_date,
        -- string
        gsd.csm_journey,
        gsd.csm_segment,
        gsd.hris_provider_main,
        gsd.hris_provider_other,
        gsd.contractor_eor_provider,
        gsd.global_payroll_provider_main,
        gsd.global_payroll_provider_other,
        gsd.domestic_payroll_provider_main,
        gsd.domestic_payroll_provider_other,
        gsd.applicant_tracking_provider,
        gsd.churned_reason,
        gsd.churned_sub_reason,
        csm.email as account_csm_email,
        csm.name as account_csm_name,
        csm.title as account_csm_job_title,
        csm.cs_role as cs_role,
        coalesce(account_csm_name, 'other') as normalized_csm_name,
        case
            when normalized_csm_name in ('csm team', 'support team', 'other') then 'no_target'
            when (
                normalized_csm_name in (
                    'csm urgent assist', 'scaled pooled', 'pooled scale', 'pooled', 'scale'
                )
            ) then 'scaled_pooled'
            else 'assigned'
        end as csm_target_group,
        csm.manager_name as account_csm_manager_name,
        csm.region as account_csm_region,
        csm.sub_region as account_csm_sub_region,
        account_owner.region as account_owner_region,
        account_owner.sub_region as account_owner_sub_region,
        -- numeric
        datediff(day, csm_et.start_date, ad.partition_date) as days_since_csm_start_date,
        o.open_opportunities,
        o.hris_opportunities,
        o.contractor_eor_opportunities,
        o.global_payroll_opportunities,
        o.domestic_payroll_opportunities,
        -- boolean
        gsd.is_escalations_only,
        gsd.has_slack_channel,
        rm.is_active_end_of_month as is_active_in_month,
        account_csm_name = 'csm urgent assist' as is_csm_scaled_pooled,
        csm.is_currently_active as is_csm_currently_active,
        coalesce(days_since_csm_start_date <= 60, false) as is_csm_ramping_up
    from account_daily as ad
        left join gs_daily as gsd
            on
                ad.organization_id = gsd.organization_id
                and ad.partition_date = gsd.partition_date
        left join salesforce_users as csm
            on ad.account_csm_id = csm.user_id
        left join employment_terms as csm_et
            on csm.email = csm_et.work_email
        left join salesforce_users as account_owner
            on ad.account_owner_id = account_owner.user_id
        left join opportunities as o
            on
                ad.partition_date = o.partition_date
                and ad.account_id = o.account_id
        left join {{ ref('int_retention_organization_monthly') }} as rm
            on
                date_trunc('month', ad.partition_date) = rm.reporting_month
                and ad.organization_id = rm.organization_id
)

select *
from final
