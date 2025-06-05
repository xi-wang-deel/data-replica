-- int_cs_tech_stack_daily.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with salesforce_users as (
    select
        name,
        manager_name,
        user_id
    from {{ ref('salesforce_users') }}
),

cs_onboarding as (
    select
        organization_id,
        min(actual_go_live_date) as actual_go_live_date
    from {{ ref('cs_onboarding') }}
    group by 1
),

onboarding_dates as ( -- First onboarding_completion_date record per org
    select
        organization_id,
        min(onboarding_completed_at) as onboarding_completed_at
    from {{ ref('int_gs_company_history') }}
    where
        onboarding_completed_at is not null
    group by 1
),

engagement_daily as (
    select
        reporting_date,
        organization_id,
        is_active_in_month,
        csm_engagement_framework_score as engagement_framework_score,
        csm_engagement_framework_status as engagement_framework_status
    from {{ ref('int_organization_engagement_daily') }}
),

opportunities as (
    select
        isod.partition_date as reporting_date,
        iso.account_id,
        count(distinct
            case
                when lower(isod.stage_name) not in ('closed lost', 'closed won', 'unqualified', 'won')
                then isod.opportunity_id
            end
        ) as open_opportunities,
        count(distinct
            case
                when lower(iso.product_code_list) like '%dhr%'
                then isod.opportunity_id
            end
        ) as hris_opportunities,
        count(distinct
            case
                when
                    lower(iso.product_code_list) like '%ic%'
                    or lower(iso.product_code_list) like '%eor%'
                    or lower(iso.product_code_list) like '%shd%'
                then isod.opportunity_id
            end
        ) as contractor_eor_opportunities,
        count(distinct
            case
                when
                    lower(iso.product_code_list) like '%gp%'
                then isod.opportunity_id
            end
        ) as global_payroll_opportunities,
        count(distinct
            case
                when
                    lower(iso.product_code_list) like '%usp%'
                then isod.opportunity_id
            end
        ) as domestic_payroll_opportunities

    from {{ ref('int_salesforce_opportunities_daily') }} as isod
        inner join {{ ref('int_salesforce_opportunities') }} as iso
            on
                isod.opportunity_id = iso.opportunity_id
                and iso.opportunity_created_at::date <= isod.partition_date
    where
        lower(isod.stage_name) not in ('closed lost', 'closed won', 'unqualified', 'won')

    group by 1, 2
),

fact_revenues_base_orgs_filter as (
    select distinct organization_id
    from {{ ref('fact_revenues_base') }}
),

organization_enriched as (
    select
        isad.partition_date as reporting_date,
        isad.account_id,
        isad.account_date_id,
        bo.organization_id,
        lower(bo.name) as organization_name,
        lower(bo.account_owner_region) as organization_region,
        lower(bo.account_owner_sub_region) as organization_sub_region,
        bo.csm_id as csm_id_current,
        su1.name as csm_name_current,
        su1.manager_name as csm_manager_name_current,
        lower(dorg.account_csm_segment) as csm_segment_current,
        isad.account_csm_id as csm_id,
        su2.name as csm_name,
        su2.manager_name as csm_manager_name,
        ed.is_active_in_month,
        coalesce(cso.actual_go_live_date, od.onboarding_completed_at) as onboarding_completion_date,
        onboarding_completion_date is not null as is_onboarding_complete,
        ed.engagement_framework_status,
        ed.engagement_framework_score,
        (
            datediff(day, isad.partition_date, current_date) = 1
            or (
                id.is_month_last_day_or_now = 1
                and id.date < current_date
            )
        ) as is_month_last_day_or_yesterday,
        o.open_opportunities,
        o.hris_opportunities,
        o.contractor_eor_opportunities,
        o.global_payroll_opportunities,
        o.domestic_payroll_opportunities

    from {{ ref('int_salesforce_accounts_daily') }} as isad
        inner join {{ ref('base_organization') }} as bo
            on
                isad.account_id = bo.account_id
                and bo.account_id is not null
        -- Joining frb to ensure we only look at the right orgs
        inner join fact_revenues_base_orgs_filter as frb
            on bo.organization_id = frb.organization_id
        left join salesforce_users as su1
            on bo.csm_id = su1.user_id
        left join salesforce_users as su2
            on isad.account_csm_id = su2.user_id
        left join cs_onboarding as cso
            on
                bo.organization_id = cso.organization_id
                -- need to ensure that cso.organization_id is not null (if the organization actually exists in cso) even if cso.actual_go_live_date is null
                and isad.partition_date >= coalesce(cso.actual_go_live_date, '1900-01-01')
        left join onboarding_dates as od
            on
                bo.organization_id = od.organization_id
                -- this join should only happen for self-onboarding companies (that don't exist in cs_onboarding)
                and cso.organization_id is null
                and isad.partition_date >= od.onboarding_completed_at
        left join engagement_daily as ed
            on
                isad.partition_date = ed.reporting_date
                and bo.organization_id = ed.organization_id
        left join {{ ref('int_date') }} as id
            on isad.partition_date = id.date
        left join opportunities as o
            on
                isad.partition_date = o.reporting_date
                and isad.account_id = o.account_id
        left join {{ ref('dim_organization') }} as dorg
            on isad.account_id = dorg.account_id
)

select *
from organization_enriched
