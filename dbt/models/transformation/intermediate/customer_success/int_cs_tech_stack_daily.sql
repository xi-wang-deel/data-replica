-- int_cs_tech_stack_daily.sql

{{ config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily'],
) }}

with

int_salesforce_accounts_daily as (
    select
        partition_date as reporting_date,
        account_id,
        account_date_id,
        organization_id,
        account_csm_id as csm_id

    from {{ ref('int_salesforce_accounts_daily') }}
),

salesforce_users as (
    select
        name,
        manager_name,
        user_id

    from {{ ref('salesforce_users') }}
),

engagement_daily as (
    select
        reporting_date,
        organization_id,
        is_active_in_month,
        has_order_form,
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

    from 
        {{ ref('int_salesforce_opportunities_daily') }} as isod
        inner join {{ ref('int_salesforce_opportunities') }} as iso
            on
                isod.opportunity_id = iso.opportunity_id
                and iso.opportunity_created_at::date <= isod.partition_date

    where lower(isod.stage_name) not in ('closed lost', 'closed won', 'unqualified', 'won')

    group by 1, 2
),

organization_contracts_daily as (
    select
        reporting_date,
        try_cast(organization_id as numeric) as organization_id,
        sum(iff(primary_product_code = 'eor', contracts_active_daily, null)) as active_eor_contracts,
        sum(iff(primary_product_code = 'gp', contracts_active_daily, null)) as active_gp_contracts,
        sum(contracts_active_daily) as active_contracts

    from {{ ref('int_organization_contracts_daily') }}

    group by all
),

last_csm_assignment as (
    select
        organization_id,
        max(last_csm_assignment_date) as last_csm_assignment_date

    from {{ ref('int_gs_company_history') }}

    group by 1
),

organization_enriched as (
    select
        isad.reporting_date,
        isad.account_id,
        isad.account_date_id,
        isad.organization_id,
        lower(bo.name) as organization_name,
        lower(bo.account_owner_region) as organization_region,
        lower(bo.account_owner_sub_region) as organization_sub_region,
        bo.csm_id as csm_id_current,
        su1.name as csm_name_current,
        su1.manager_name as csm_manager_name_current,
        lower(bo.account_csm_segment) as csm_segment_current,
        isad.csm_id,
        su2.name as csm_name,
        su2.manager_name as csm_manager_name,
        ed.is_active_in_month,
        ed.has_order_form,
        ed.engagement_framework_status,
        ed.engagement_framework_score,
        (
            datediff(day, isad.reporting_date, current_date) = 1
            or (
                id.is_month_last_day_or_now = 1
                and id.date < current_date
            )
        ) as is_month_last_day_or_yesterday,
        o.open_opportunities,
        o.hris_opportunities,
        o.contractor_eor_opportunities,
        o.global_payroll_opportunities,
        o.domestic_payroll_opportunities,
        coalesce(
            ocd.active_eor_contracts is not null
            and ocd.active_contracts is not null
            and ocd.active_eor_contracts = ocd.active_contracts,
            false
        ) as is_eor_only,
        coalesce(
            ocd.active_eor_contracts is not null
            and ocd.active_gp_contracts is not null
            and ocd.active_contracts is not null
            and ocd.active_eor_contracts + ocd.active_gp_contracts = ocd.active_contracts,
            false
        ) as is_eor_and_gp_only,
        ocd.active_eor_contracts,
        lca.last_csm_assignment_date

    from
        int_salesforce_accounts_daily as isad
        left join {{ ref('base_organization') }} as bo
            on
                isad.organization_id = bo.organization_id
        left join salesforce_users as su1
            on
                bo.csm_id = su1.user_id
        left join salesforce_users as su2
            on
                isad.csm_id = su2.user_id
        left join engagement_daily as ed
            on
                isad.reporting_date = ed.reporting_date
                and bo.organization_id = ed.organization_id
        left join {{ ref('int_date') }} as id
            on
                isad.reporting_date = id.date
        left join opportunities as o
            on
                isad.reporting_date = o.reporting_date
                and isad.account_id = o.account_id
        left join organization_contracts_daily as ocd
            on
                isad.reporting_date = ocd.reporting_date
                and isad.organization_id = ocd.organization_id
        left join last_csm_assignment as lca
            on
                isad.organization_id = lca.organization_id

    where isad.organization_id is not null
)

select *

from organization_enriched
