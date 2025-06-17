-- rpt_organizations_without_custom_redlines_access.sql

{{ config(
    materialized = 'table',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_salesforce_reports']
) }}

with customers as (
    select
        organization_id,
        segment,
        sum(iff(datediff(month, reporting_month, date_trunc(month, current_date)) = 1, saas_revenue_usd * 12, 0)) as saas_arr_lm,
        sum(iff(datediff(month, reporting_month, date_trunc(month, current_date)) = 0, saas_revenue_usd * 12, 0)) as saas_arr_cm,
        greatest_ignore_nulls(saas_arr_lm, saas_arr_cm, 0) as saas_arr,
        coalesce(max(case when primary_product_code = 'eor' then contracts_active_monthly end), 0) as eor_contracts_active
    from {{ ref('fact_organization_product_monthly') }}
    where
        datediff(month, reporting_month, date_trunc(month, current_date)) in (0, 1) -- in the current + previous month
        and organization_id != 'no_organization_attributed'
    group by all
),

onboarding_opps as (
    select
        a.organization_id,
        boolor_agg(so.opportunity_type = 'New Business') as is_new_business_opp,
        coalesce(sum(case
            when
                li.product_code = 'EOR'
                and li.order_form_year = 'Year 1'
                then li.line_item_quantity
        end), 0) as pipeline_eor_contracts_in_onboarding,
        coalesce(sum(li.expected_mrr * 12), 0)::int as pipeline_arr_in_onboarding
    from {{ ref('salesforce_opportunity_line_items') }} as li
        left join {{ ref('salesforce_opportunities') }} as so
            on li.opportunity_id = so.opportunity_id
        left join {{ ref('salesforce_accounts') }} as a
            on so.account_id = a.account_id
    where
        so.stage_name = 'Onboarding'
        and a.organization_id is not null
    group by all
),

onboarding_eor_contracts as (
    select
        organization_id,
        count(distinct contract_oid) as eor_contracts_onboarding
    from {{ ref('dim_contracts') }}
    where
        contract_type = 'eor'
        and status in ('waiting_for_employee_sign', 'onboarding', 'awaiting_deposit_payment')
        and is_active_now = false
    group by all
),

org_enriched as (
    select
        c.organization_id,
        c.segment,
        c.saas_arr,
        coalesce(o.pipeline_arr_in_onboarding, 0) as pipeline_arr_in_onboarding,
        c.eor_contracts_active,
        coalesce(o.pipeline_eor_contracts_in_onboarding, 0) as pipeline_eor_contracts_in_onboarding,
        coalesce(e.eor_contracts_onboarding, 0) as eor_contracts_onboarding,
        coalesce(o.is_new_business_opp, false) as has_new_biz_onboarding_opp,
        (
            c.saas_arr -- current saas ARR
            + coalesce(o.pipeline_arr_in_onboarding, 0) -- onboarding opps
            < 7500

            and c.eor_contracts_active -- active eor contracts
            + greatest_ignore_nulls(o.pipeline_eor_contracts_in_onboarding, e.eor_contracts_onboarding, 0) -- onboarding contracts
            <= 1

            and c.segment != 'ENT' -- ENT excluded from list
        ) as has_met_criteria
    from customers as c
        left join onboarding_opps as o
            on c.organization_id = o.organization_id
        left join onboarding_eor_contracts as e
            on c.organization_id = e.organization_id
),

final as (
    select
        organization_id,
        segment,
        saas_arr,
        pipeline_arr_in_onboarding,
        eor_contracts_active,
        pipeline_eor_contracts_in_onboarding,
        eor_contracts_onboarding,
        has_new_biz_onboarding_opp
    from org_enriched
    where has_met_criteria
    union all
    select
        organization_id,
        'no_segment_attributed' as segment,
        0 as saas_arr,
        pipeline_arr_in_onboarding,
        0 as eor_contracts_active,
        pipeline_eor_contracts_in_onboarding,
        0 as eor_contracts_onboarding,
        is_new_business_opp
    from onboarding_opps as oo
    where
        oo.pipeline_eor_contracts_in_onboarding <= 1
        and oo.pipeline_arr_in_onboarding < 7500
        and oo.organization_id not in (select enr.organization_id from org_enriched as enr)
)

select distinct organization_id from final
