-- rpt_product_pipeline_sales_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily'],
    persist_docs={"relation": true, "columns": true}
) }}

with dim_organization as (
    select
        account_id,
        organization_id,
        company_segment
    from
        {{ ref('dim_organization') }}
    where
        account_id is not null
),

median_pricing as (
    -- Get median pricing for salesforce line item product name
    select
        soli.product_name,
        soli.line_item_country_name as country_name,
        dc.alpha_2 as country_code,
        median(soli.net_price) as median_net_price
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join {{ ref('salesforce_opportunities') }} as so
            on soli.opportunity_id = so.opportunity_id
        left join {{ ref('dim_country') }} as dc
            on soli.line_item_country_name = dc.alpha_2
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

stage_analysis_by_region as (
    select
        opportunity_type,
        coalesce(opportunity_owner_region, 'GLOBAL') as opportunity_owner_region,
        product_code_list,
        stage_name_ordered,
        stage_name,
        count(reached_stage_date) as num_total_opportunities,
        avg(days_to_next_stage) as avg_days_to_next_stage,
        avg(days_to_onboarding) as avg_days_to_onboarding,
        count(
            case
                when
                    opportunity_close_date > reached_stage_date
                    and opportunity_close_date <= dateadd('month', 6, reached_stage_date)
                    then days_to_closed_won
            end
        ) as num_closed_opportunities_6_month,
        num_closed_opportunities_6_month / nullif(num_total_opportunities, 0) as winrate_6_month
    from
        {{ ref('rpt_product_pipeline_stage_analysis') }}
    where
        opportunity_owner_region in ('AMS', 'APAC', 'EMEA', 'BRAZIL')
    group by grouping sets (
        (opportunity_type, opportunity_owner_region, product_code_list, stage_name_ordered, stage_name), -- by region
        (opportunity_type, product_code_list, stage_name_ordered, stage_name) -- global
    )
),

salesforce_opportunity_line_items as (
    -- Salesforce line items for estimating future onboardings
    select
        so.account_id,
        sa.organization_id,
        soli.line_item_country_name as country_name,
        dc.alpha_2 as country_code,

        -- GP specific
        dc.payroll_region,
        dc.payroll_subregion,
        dc.payroll_region_tier,

        do.company_segment as segment,
        soli.opportunity_id,
        so.opportunity_name,
        so.opportunity_type,
        so.stage_name,
        soli.line_item_id,
        so.product_code_list,
        soli.product_name,
        dc.deel_region as line_item_region,
        sa.account_owner_id_current as opportunity_owner_id,
        su1.name as opportunity_owner_name,
        so.num_days_since_last_stage_change,
        soli.line_item_created_at,
        so.opportunity_close_date,
        so.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        mp.median_net_price,
        sum(
            coalesce(
                soli.line_item_quantity_first_pay_cycle,
                soli.line_item_quantity,
                0
            )
        ) as coalesced_line_item_quantity
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
        left join median_pricing as mp
            on
                soli.product_name = mp.product_name
                and soli.line_item_country_name = mp.country_name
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

-- TODO: Add logic for local region product code list aggregation
soli_with_sa as (
    select
        soli.*,
        sum(sabr.avg_days_to_next_stage * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_next_stage,
        sum(sabr.avg_days_to_onboarding * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_onboarding,
        case
            when soli.stage_name in ('Onboarding', 'Closed Won') then 1
            else sum(sabr.winrate_6_month * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities)
        end as avg_winrate_6_month
    from salesforce_opportunity_line_items as soli
        left join stage_analysis_by_region as sabr
            on (
                soli.opportunity_type = sabr.opportunity_type
                and soli.stage_name = sabr.stage_name
                and (
                    (
                        soli.line_item_region = sabr.opportunity_owner_region
                        and soli.product_code_list = sabr.product_code_list
                        and sabr.num_total_opportunities >= 30
                    )
                    or (
                        sabr.opportunity_owner_region = 'GLOBAL'
                        and (
                            (
                                -- enough product code data
                                soli.product_code_list = sabr.product_code_list
                                and sabr.num_total_opportunities >= 30
                            )
                            or (
                                -- not enough product code data
                                sabr.product_code_list like concat('%', soli.product_code_list, '%')
                                or soli.product_code_list like concat('%', sabr.product_code_list, '%')
                            )
                        )
                    )
                )
            )
    group by all
),

final as (
    -- Estimating onboarding start dates from Salesforce line items
    select
        -- Basic client information
        soli.account_id,
        soli.organization_id,
        soli.country_name,
        soli.country_code,
        soli.segment,
        soli.payroll_region,
        soli.payroll_subregion,
        soli.payroll_region_tier,

        -- Salesforce line items
        soli.opportunity_id,
        soli.opportunity_name,
        soli.opportunity_type,
        soli.stage_name,
        soli.line_item_id,
        soli.product_code_list,
        soli.product_name,
        soli.opportunity_owner_id,
        soli.opportunity_owner_name,
        soli.line_item_region,
        soli.num_days_since_last_stage_change,
        soli.line_item_created_at,
        soli.opportunity_close_date,
        soli.first_invoice_date,
        soli.order_form_start_date,
        soli.order_form_year,
        soli.coalesced_line_item_quantity,
        soli.median_net_price,
        case
            when soli.stage_name in (
                'Pre-Qualification',
                'Sales Qualified',
                'Evaluation'
            ) then 'Early Sales Pipeline'
            when soli.stage_name in ('Proposal \\ Negotiation', 'Mutual Agreement') then 'Late Sales Pipeline'
            when soli.stage_name in ('Onboarding', 'Closed Won') then 'Signed'
        end as pipeline_class,

        -- Onboarding estimation business logic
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
            when soli.opportunity_type = 'New Business' then dateadd('day', 60, current_date())
            else dateadd('day', 30, current_date())
        end + num_days_estimated_to_onboarding - soli.num_days_since_last_stage_change as estimated_start_date,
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
        end as adjusted_estimated_start_date,
        case
            when soli.stage_name in ('Onboarding', 'Closed Won') then 1
            when soli.product_code_list like '%gp%'
                then
                    case soli.stage_name
                        when 'Sales Qualified' then 0.0371
                        when 'Evaluation' then 0.0811
                        when 'Proposal \\ Negotiation' then 0.2116
                        when 'Mutual Agreement' then 0.61
                    end
            when soli.product_code_list like '%eor%'
                then
                    case soli.stage_name
                        when 'Sales Qualified' then 0.1642
                        when 'Evaluation' then 0.2070
                        when 'Proposal \\ Negotiation' then 0.3727
                        when 'Mutual Agreement' then 0.7667
                    end
        end as winrate,
        soli.coalesced_line_item_quantity * winrate as adjusted_quantity,
        case
            when soli.opportunity_type = 'New Business' then winrate
            else 0
        end as adjusted_entity_quantity,
        adjusted_quantity * soli.median_net_price as mrr,

        -- Onboarding estimation dynamic logic
        soli.avg_days_to_next_stage as dynamic_avg_days_to_next_stage,
        soli.avg_days_to_onboarding as dynamic_avg_days_to_onboarding,
        soli.avg_winrate_6_month as dynamic_avg_winrate_6_month,
        case
            when soli.stage_name in ('Closed Won', 'Onboarding') then false
            when soli.num_days_since_last_stage_change > dynamic_avg_days_to_next_stage * 2 then true
            else false
        end as dynamic_is_stale_opportunity,
        case
            when soli.opportunity_type = 'New Business' then dateadd('day', 60, current_date())
            else dateadd('day', 30, current_date())
        end + dynamic_avg_days_to_onboarding - soli.num_days_since_last_stage_change as dynamic_estimated_start_date,
        case
            when
                dynamic_estimated_start_date is not null
                and naive_start_date < dynamic_estimated_start_date then dynamic_estimated_start_date
            else naive_start_date
        end as dynamic_later_naive_or_estimated_start_date,
        coalesce(
            datediff('day', current_date(), dynamic_later_naive_or_estimated_start_date) > 0
            and datediff('day', current_date(), dynamic_later_naive_or_estimated_start_date) <= 60
            and soli.stage_name not in ('Closed Won', 'Onboarding'), false
        ) as dynamic_is_unrealistic_later_start_date,
        case
            when
                pipeline_class = 'Early Sales Pipeline'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 4 then dateadd('day', 120, current_date())
            when
                pipeline_class = 'Late Sales Pipeline'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 3 then dateadd('day', 90, current_date())
            when
                pipeline_class = 'Signed'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 2 then dateadd('day', 60, current_date())
            else dynamic_later_naive_or_estimated_start_date
        end as dynamic_adjusted_estimated_start_date,
        soli.coalesced_line_item_quantity * dynamic_avg_winrate_6_month as dynamic_adjusted_quantity,
        case
            when soli.opportunity_type = 'New Business' then dynamic_avg_winrate_6_month
            else 0
        end as dynamic_adjusted_entity_quantity,
        dynamic_adjusted_quantity * soli.median_net_price as dynamic_mrr
    from
        soli_with_sa as soli
)

select *
from
    final
