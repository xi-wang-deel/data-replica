-- rpt_product_pipeline_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['ml'],
    persist_docs={"relation": true, "columns": true}
) }}

with dim_organization as (
    select
        organization_id,
        account_id,
        company_segment
    from
        {{ ref('dim_organization') }}
    where
        account_id is not null
),

median_price_per_country as (
    -- Get median pricing for salesforce line item product name
    select
        soli.product_name,
        soli.line_item_country_name,
        median(soli.net_price) as median_net_price
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join {{ ref('salesforce_opportunities') }} as so
            on soli.opportunity_id = so.opportunity_id
    where
        (
            soli.order_form_year is null
            or soli.order_form_year = 'Year 1'
        )
        and so.opportunity_close_date >= dateadd('month', -3, date_trunc('month', current_date()))
        and so.opportunity_close_date < dateadd('month', 1, date_trunc('month', current_date()))
        and so.stage_name = 'Closed Won'
    group by all
),

active_contracts_month as (
    -- Deel admin for getting onboardings that already happened
    -- TODO: update to use more than GP
    select
        fgea.payroll_legal_entity_id as entity_id,
        fgea.organization_id,
        dc.name as country_name,
        dge.country_code,
        dge.has_embedded_payroll_enabled,
        dge.is_soft_gp_enabled,
        fat.is_pay_group,
        fpc.experience_type,
        count(
            distinct case
                when not fgea.is_parallel_payroll then fgea.contract_oid
            end
        ) as num_active_contracts,
        count(
            distinct case
                when fgea.is_parallel_payroll then fgea.contract_oid
            end
        ) as num_active_contracts_parallel
    from
        {{ ref('fact_gp_employments_activity') }} as fgea
        left join {{ ref('dim_gp_entities') }} as dge
            on fgea.payroll_legal_entity_id = dge.payroll_legal_entity_id
        left join {{ ref('fact_payroll_cycles') }} as fpc
            on fgea.payroll_event_id = fpc.payroll_event_id
        left join {{ ref('fact_admin_tags') }} as fat
            on fgea.organization_id = fat.organization_id
        left join {{ ref('dim_country') }} as dc
            on dge.country_code = dc.alpha_2
    where
        fgea.activity_date >= date_trunc('month', current_date())
        and fgea.activity_date < dateadd('month', 1, date_trunc('month', current_date()))
    group by all
),

salesforce_opportunity_line_items as (
    -- Salesforce line items for estimating future onboardings
    select
        so.account_id,
        sa.organization_id,
        sa.account_name,
        soli.line_item_country_name as country_name,
        dc.alpha_2 as country_code,
        -- TODO: remove this once new logic is in
        do.company_segment as segment,
        soli.opportunity_id,
        so.opportunity_name,
        soli.product_name,
        so.product_code_list,
        dc.deel_region as line_item_region,
        so.opportunity_type,
        so.stage_name,
        sa.account_owner_id_current as opportunity_owner_id,
        su1.name as opportunity_owner_name,
        so.num_days_since_last_stage_change,
        soli.line_item_created_at,
        so.opportunity_close_date,
        so.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        mppc.median_net_price,
        sum(
            coalesce(
                soli.line_item_quantity_first_pay_cycle,
                soli.line_item_quantity,
                0
            )
        ) as coalesced_line_item_quantity
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join median_price_per_country as mppc
            on
                soli.product_name = mppc.product_name
                and soli.line_item_country_name = mppc.line_item_country_name
        left join {{ ref('salesforce_opportunities') }} as so
            on soli.opportunity_id = so.opportunity_id
        left join {{ ref('salesforce_accounts') }} as sa
            on so.account_id = sa.account_id
        left join {{ ref('salesforce_users') }} as su1
            on sa.account_owner_id_current = su1.user_id
        left join {{ ref('salesforce_users') }} as su2
            on so.opportunity_owner_id = su2.user_id
        left join {{ ref('dim_country') }} as dc
            on soli.line_item_country_name = dc.name
        left join dim_organization as do
            on so.account_id = do.account_id
    group by all
),

cs_onboarding as (
    -- Gainsight projects for getting current onboardings
    select
        co.organization_id,
        co.sf_account_id,
        co.sf_opportunity_id,
        co.success_plan_name,
        co.success_plan_url,
        co.success_plan_type,
        co.success_plan_country as country_name,
        dc.alpha_2 as country_code,
        co.entity_id,
        co.sf_owner_id as success_plan_owner_id,
        co.owner_name as success_plan_owner_name,
        co.success_plan_status,
        co.planned_go_live_date,
        co.actual_go_live_date,
        sum(co.employees_onboarded) as employees_onboarded
    from
        {{ ref('cs_onboarding') }} as co
        left join {{ ref('dim_country') }} as dc
            on co.success_plan_country = dc.name
    group by all
),

soli_with_estimates as (
    -- Estimating onboarding start dates from Salesforce line items
    select
        soli.*,
        case
            when soli.stage_name in (
                'Pre-Qualification',
                'Sales Qualified',
                'Evaluation'
            ) then 'Early Sales Pipeline'
            when soli.stage_name in ('Proposal \\ Negotiation', 'Mutual Agreement') then 'Late Sales Pipeline'
            when soli.stage_name in ('Onboarding', 'Closed Won') then 'Signed'
        end as pipeline_class,
        case
            when soli.segment = 'ENT'
                then (
                    case
                        when soli.stage_name = 'Pre-Qualification' then 210
                        when soli.stage_name = 'Sales Qualified' then 180
                        when soli.stage_name = 'Evaluation' then 150
                        when soli.stage_name = 'Proposal \\ Negotiation' then 120
                        when soli.stage_name = 'Mutial Agreement' then 60
                        when soli.stage_name = 'Onboarding' then 0
                        when soli.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when soli.stage_name = 'Pre-Qualification' then 175
                    when soli.stage_name = 'Sales Qualified' then 150
                    when soli.stage_name = 'Evaluation' then 125
                    when soli.stage_name = 'Proposal \\ Negotiation' then 100
                    when soli.stage_name = 'Mutial Agreement' then 40
                    when soli.stage_name = 'Onboarding' then 0
                    when soli.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_to_onboarding,
        case
            when soli.segment = 'ENT'
                then (
                    case
                        when soli.stage_name = 'Pre-Qualification' then 30
                        when soli.stage_name = 'Sales Qualified' then 30
                        when soli.stage_name = 'Evaluation' then 30
                        when soli.stage_name = 'Proposal \\ Negotiation' then 60
                        when soli.stage_name = 'Mutial Agreement' then 60
                        when soli.stage_name = 'Onboarding' then 60
                        when soli.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when soli.stage_name = 'Pre-Qualification' then 25
                    when soli.stage_name = 'Sales Qualified' then 25
                    when soli.stage_name = 'Evaluation' then 25
                    when soli.stage_name = 'Proposal \\ Negotiation' then 50
                    when soli.stage_name = 'Mutial Agreement' then 50
                    when soli.stage_name = 'Onboarding' then 60
                    when soli.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_in_stage,
        case
            when soli.stage_name in ('Closed Won', 'Onboarding') then false
            when soli.num_days_since_last_stage_change > num_days_estimated_in_stage * 2 then true
            else false
        end as is_stale_opportunity,
        coalesce(soli.order_form_start_date, soli.opportunity_close_date) as naive_start_date,
        case
            when soli.opportunity_type = 'New Business'
                then dateadd(
                    'day',
                    60 + num_days_estimated_to_onboarding - soli.num_days_since_last_stage_change,
                    current_date()
                )
            else dateadd(
                'day',
                30 + num_days_estimated_to_onboarding - soli.num_days_since_last_stage_change,
                current_date()
            )
        end as estimated_start_date,
        case
            when
                estimated_start_date is not null
                and naive_start_date < estimated_start_date then estimated_start_date
            else naive_start_date
        end as later_naive_or_estimated_start_date,
        coalesce(
            datediff('day', current_date(), later_naive_or_estimated_start_date) > 0
            and datediff('day', current_date(), later_naive_or_estimated_start_date) <= 60
            and soli.stage_name not in ('Closed Won', 'Onboarding'), false
        ) as is_unrealistic_later_start_date,
        case
            when
                pipeline_class = 'Early Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 4 then dateadd('day', 120, current_date())
            when
                pipeline_class = 'Late Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 3 then dateadd('day', 90, current_date())
            when
                pipeline_class = 'Signed'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 2 then dateadd('day', 60, current_date())
            else later_naive_or_estimated_start_date
        end as adjusted_estimated_start_date
    from
        salesforce_opportunity_line_items as soli
        -- TODO: readd this for new logic
        -- left join {{ ref('rpt_product_pipeline_stage_analysis') }} as ppsa
        --     on
        --         ppsa.product_code like '%' + soli.product_code_list + '%'
        --         and soli.opportunity_type = ppsa.opportunity_type
),

final as (
    select
        -- Basic client information
        coalesce(soli.account_id, co.sf_account_id) as account_id,
        coalesce(
            soli.organization_id,
            co.organization_id,
            acm.organization_id
        ) as organization_id,
        coalesce(co.entity_id, acm.entity_id)::number as entity_id,
        coalesce(
            soli.country_name,
            co.country_name,
            acm.country_name
        ) as country_name,
        coalesce(
            soli.country_code,
            co.country_code,
            acm.country_code
        ) as country_code,
        soli.segment,

        -- Salesforce line items
        soli.opportunity_id,
        soli.opportunity_name,
        soli.opportunity_owner_id,
        soli.opportunity_owner_name,
        soli.product_name,
        soli.product_code_list,
        soli.line_item_region,
        soli.opportunity_type,
        soli.stage_name,
        soli.num_days_since_last_stage_change,
        soli.line_item_created_at,
        soli.opportunity_close_date,
        soli.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        soli.coalesced_line_item_quantity,
        soli.median_net_price,

        -- Gainsight onboarding projects
        co.success_plan_name,
        co.success_plan_url,
        co.success_plan_type,
        co.success_plan_owner_id,
        co.success_plan_owner_name,
        co.success_plan_status,
        co.planned_go_live_date,
        co.actual_go_live_date,
        co.employees_onboarded,

        -- Currently active contracts
        acm.has_embedded_payroll_enabled,
        acm.is_soft_gp_enabled,
        acm.is_pay_group,
        acm.experience_type,
        acm.num_active_contracts,
        acm.num_active_contracts_parallel,

        -- Onboarding timing estimation
        case
            when co.employees_onboarded is not null then 'Onboarding'
            else soli.pipeline_class
        end as pipeline_class,
        soli.is_stale_opportunity,
        soli.naive_start_date,
        soli.estimated_start_date,
        soli.later_naive_or_estimated_start_date,
        soli.is_unrealistic_later_start_date,
        soli.adjusted_estimated_start_date,
        soli.num_days_estimated_to_onboarding,
        soli.num_days_estimated_in_stage,
        coalesce(co.actual_go_live_date, co.planned_go_live_date) as coalesced_go_live_date,

        -- Onboarding count and mrr estimation
        case
            when
                not soli.is_stale_opportunity
                and co.employees_onboarded is null
                and (
                    soli.opportunity_type = 'Existing Business'
                    or (
                        acm.num_active_contracts is null
                        and acm.num_active_contracts_parallel is null
                    )
                ) then soli.coalesced_line_item_quantity
            else 0
        end as quantity_sales,
        case
            when
                soli.opportunity_type = 'Existing Business'
                or (
                    acm.num_active_contracts is null
                    and acm.num_active_contracts_parallel is null
                ) then co.employees_onboarded
            else 0
        end as quantity_onboarding,
        case
            when soli.stage_name = 'Sales Qualified' then quantity_sales * 0.0371
            when soli.stage_name = 'Evaluation' then quantity_sales * 0.0811
            when soli.stage_name = 'Proposal \\ Negotiation' then quantity_sales * 0.2116
            when soli.stage_name = 'Mutual Agreement' then quantity_sales * 0.61
            when soli.stage_name in ('Onboarding', 'Closed Won') then quantity_sales * 1
        end as adjusted_quantity_sales,
        adjusted_quantity_sales * soli.median_net_price as mrr_sales,
        quantity_onboarding * soli.median_net_price as mrr_onboarding,
        coalesce(mrr_sales, 0) + coalesce(mrr_onboarding, 0) as mrr_total
    from
        soli_with_estimates as soli
        full join cs_onboarding as co
            on
                soli.opportunity_id = co.sf_opportunity_id
                and soli.country_name = co.country_name
        full join active_contracts_month as acm
            on
                soli.organization_id = acm.organization_id
                and co.country_code = acm.country_code
    group by all
)

select *
from
    final
