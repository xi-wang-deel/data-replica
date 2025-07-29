-- rpt_product_pipeline_sales_forecast.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily'],
    persist_docs={"relation": true, "columns": true}
) }}

{% set mapping = {
    "cote divoire": "Côte d'Ivoire",
    "brunei": "Brunei Darussalam"
} %}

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

countries as (
    select
        lower(trim(name)) as lower_name,
        lower(trim(webflow_name)) as webflow_name,
        lower(trim(official_name)) as official_name,
        alpha_2 as country_code,
        payroll_region,
        payroll_subregion,
        payroll_region_tier,
        deel_region as line_item_region
    from {{ ref('dim_country') }}
),

line_items as (
    select
        soli.*,
        case
            {% for incorrect, correct in mapping.items() %}
                when lower(soli.line_item_country_name) = '{{ incorrect.replace("'", "''") }}' then '{{ correct.replace("'", "''") }}'
            {% endfor %}
            else soli.line_item_country_name
        end as country_name
    from
        {{ ref('salesforce_opportunity_line_items') }} as soli
),

median_pricing as (
    -- Get median pricing for salesforce line item product name
    select
        li.product_name,
        li.country_name,
        median(li.net_price) as median_net_price
    from
        line_items as li
        left join {{ ref('salesforce_opportunities') }} as so
            on li.opportunity_id = so.opportunity_id
    where
        (
            li.order_form_year is null
            or li.order_form_year = 'Year 1'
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
        stage_index,
        stage_name,
        count(reached_stage_date) as num_total_opportunities,
        avg(days_to_next_stage) as avg_days_to_next_stage,
        avg(days_to_onboarding) as avg_days_to_onboarding,
        avg(days_to_go_live) as avg_days_to_go_live,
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
        (opportunity_type, opportunity_owner_region, product_code_list, stage_index, stage_name), -- by region
        (opportunity_type, product_code_list, stage_index, stage_name) -- global
    )
),

line_items_joined as (
    -- Salesforce line items for estimating future onboardings
    select
        so.account_id,
        sa.organization_id,
        li.country_name,
        c.country_code,

        -- GP specific
        c.payroll_region,
        c.payroll_subregion,
        c.payroll_region_tier,

        do.company_segment as segment,
        li.opportunity_id,
        so.opportunity_name,
        so.opportunity_type,
        so.stage_name,
        li.line_item_id,
        so.product_code_list,
        li.product_name,
        c.line_item_region,
        sa.account_owner_id_current as opportunity_owner_id,
        su1.name as opportunity_owner_name,
        so.num_days_since_last_stage_change,
        li.line_item_created_at,
        so.opportunity_close_date,
        so.first_invoice_date,
        li.order_form_start_date,
        li.order_form_year,
        mp.median_net_price,
        sum(
            coalesce(
                li.line_item_quantity_first_pay_cycle,
                li.line_item_quantity,
                0
            )
        ) as coalesced_line_item_quantity
    from
        line_items as li
        left join median_pricing as mp
            on
                li.product_name = mp.product_name
                and li.line_item_country_name = mp.country_name
        left join {{ ref('salesforce_opportunities') }} as so
            on li.opportunity_id = so.opportunity_id
        left join {{ ref('salesforce_accounts') }} as sa
            on so.account_id = sa.account_id
        left join {{ ref('salesforce_users') }} as su1
            on sa.account_owner_id_current = su1.user_id
        left join {{ ref('salesforce_users') }} as su2
            on so.opportunity_owner_id = su2.user_id
        left join countries as c
            on lower(li.country_name) in (c.webflow_name, c.lower_name, c.official_name)
        left join dim_organization as do
            on so.account_id = do.account_id
    group by all
),

-- TODO: Add logic for local region product code list aggregation
line_items_stage_analysis as (
    select
        lij.*,
        sum(sabr.avg_days_to_next_stage * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_next_stage,
        sum(sabr.avg_days_to_onboarding * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_onboarding,
        sum(sabr.avg_days_to_go_live * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_go_live,
        case
            when lij.stage_name in ('Onboarding', 'Closed Won') then 1
            else sum(sabr.winrate_6_month * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities)
        end as avg_winrate_6_month
    from line_items_joined as lij
        left join stage_analysis_by_region as sabr
            on (
                lij.opportunity_type = sabr.opportunity_type
                and lij.stage_name = sabr.stage_name
                and (
                    (
                        lij.line_item_region = sabr.opportunity_owner_region
                        and lij.product_code_list = sabr.product_code_list
                        and sabr.num_total_opportunities >= 30
                    )
                    or (
                        sabr.opportunity_owner_region = 'GLOBAL'
                        and (
                            (
                                -- enough product code data
                                lij.product_code_list = sabr.product_code_list
                                and sabr.num_total_opportunities >= 30
                            )
                            or (
                                -- not enough product code data
                                sabr.product_code_list like concat('%', lij.product_code_list, '%')
                                or lij.product_code_list like concat('%', sabr.product_code_list, '%')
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
        lisa.account_id,
        lisa.organization_id,
        lisa.country_name,
        lisa.country_code,
        lisa.segment,
        lisa.payroll_region,
        lisa.payroll_subregion,
        lisa.payroll_region_tier,

        -- Salesforce line items
        lisa.opportunity_id,
        lisa.opportunity_name,
        lisa.opportunity_type,
        lisa.stage_name,
        lisa.line_item_id,
        lisa.product_code_list,
        lisa.product_name,
        lisa.opportunity_owner_id,
        lisa.opportunity_owner_name,
        lisa.line_item_region,
        lisa.num_days_since_last_stage_change,
        lisa.line_item_created_at,
        lisa.opportunity_close_date,
        lisa.first_invoice_date,
        lisa.order_form_start_date,
        lisa.order_form_year,
        lisa.coalesced_line_item_quantity,
        lisa.median_net_price,
        case
            when lisa.stage_name in (
                'Pre-Qualification',
                'Sales Qualified',
                'Evaluation'
            ) then 'Early Sales Pipeline'
            when lisa.stage_name in ('Proposal \\ Negotiation', 'Mutual Agreement') then 'Late Sales Pipeline'
            when lisa.stage_name in ('Onboarding', 'Closed Won') then 'Signed'
        end as pipeline_class,

        -- Onboarding estimation business logic
        case
            when lisa.segment = 'ENT'
                then (
                    case
                        when lisa.stage_name = 'Pre-Qualification' then 210
                        when lisa.stage_name = 'Sales Qualified' then 180
                        when lisa.stage_name = 'Evaluation' then 150
                        when lisa.stage_name = 'Proposal \\ Negotiation' then 120
                        when lisa.stage_name = 'Mutual Agreement' then 60
                        when lisa.stage_name = 'Onboarding' then 0
                        when lisa.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when lisa.stage_name = 'Pre-Qualification' then 175
                    when lisa.stage_name = 'Sales Qualified' then 150
                    when lisa.stage_name = 'Evaluation' then 125
                    when lisa.stage_name = 'Proposal \\ Negotiation' then 100
                    when lisa.stage_name = 'Mutual Agreement' then 40
                    when lisa.stage_name = 'Onboarding' then 0
                    when lisa.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_to_onboarding,
        case
            when lisa.segment = 'ENT'
                then (
                    case
                        when lisa.stage_name = 'Pre-Qualification' then 30
                        when lisa.stage_name = 'Sales Qualified' then 30
                        when lisa.stage_name = 'Evaluation' then 30
                        when lisa.stage_name = 'Proposal \\ Negotiation' then 60
                        when lisa.stage_name = 'Mutual Agreement' then 60
                        when lisa.stage_name = 'Onboarding' then 60
                        when lisa.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when lisa.stage_name = 'Pre-Qualification' then 25
                    when lisa.stage_name = 'Sales Qualified' then 25
                    when lisa.stage_name = 'Evaluation' then 25
                    when lisa.stage_name = 'Proposal \\ Negotiation' then 50
                    when lisa.stage_name = 'Mutual Agreement' then 50
                    when lisa.stage_name = 'Onboarding' then 60
                    when lisa.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_in_stage,
        case
            when lisa.stage_name in ('Closed Won', 'Onboarding') then false
            when lisa.num_days_since_last_stage_change > num_days_estimated_in_stage * 2 then true
            else false
        end as is_stale_opportunity,
        case
            when
                lisa.stage_name in ('Mutual Agreement', 'Onboarding', 'Closed Won')
                then coalesce(lisa.order_form_start_date, lisa.opportunity_close_date)
            else lisa.opportunity_close_date
        end as naive_start_date,
        case
            when lisa.opportunity_type = 'New Business' then dateadd('day', 60, current_date())
            else dateadd('day', 30, current_date())
        end + num_days_estimated_to_onboarding - lisa.num_days_since_last_stage_change as estimated_start_date,
        case
            when
                estimated_start_date is not null
                and naive_start_date < estimated_start_date then estimated_start_date
            else naive_start_date
        end as later_naive_or_estimated_start_date,
        coalesce(
            datediff('day', current_date(), later_naive_or_estimated_start_date) > 0
            and datediff('day', current_date(), later_naive_or_estimated_start_date) <= 60
            and lisa.stage_name not in ('Closed Won', 'Onboarding'), false
        ) as is_unrealistic_later_start_date,
        case
            when
                pipeline_class = 'Early Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 4 then dateadd('day', 90, current_date())
            when
                pipeline_class = 'Late Sales Pipeline'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 3 then dateadd('day', 60, current_date())
            when
                pipeline_class = 'Signed'
                and datediff('month', current_date(), later_naive_or_estimated_start_date) <= 2 then dateadd('day', 30, current_date())
            else later_naive_or_estimated_start_date
        end as adjusted_estimated_start_date,
        case
            when lisa.stage_name in ('Onboarding', 'Closed Won') then 1
            when lisa.product_code_list like '%gp%'
                then
                    case lisa.stage_name
                        when 'Sales Qualified' then 0.0371
                        when 'Evaluation' then 0.0811
                        when 'Proposal \\ Negotiation' then 0.2116
                        when 'Mutual Agreement' then 0.61
                    end
            when lisa.product_code_list like '%eor%'
                then
                    case lisa.stage_name
                        when 'Sales Qualified' then 0.1642
                        when 'Evaluation' then 0.2070
                        when 'Proposal \\ Negotiation' then 0.3727
                        when 'Mutual Agreement' then 0.7667
                    end
        end as winrate,
        lisa.coalesced_line_item_quantity * winrate as adjusted_quantity,
        winrate as adjusted_entity_quantity,
        adjusted_quantity * lisa.median_net_price as mrr,

        -- Onboarding estimation dynamic timing logic
        lisa.avg_days_to_next_stage as dynamic_avg_days_to_next_stage,
        lisa.avg_days_to_onboarding as dynamic_avg_days_to_onboarding,
        lisa.avg_days_to_go_live as dynamic_avg_days_to_go_live,
        lisa.avg_winrate_6_month as dynamic_avg_winrate_6_month,
        case
            when lisa.stage_name in ('Closed Won', 'Onboarding') then false
            when lisa.num_days_since_last_stage_change > dynamic_avg_days_to_next_stage * 2 then true
            else false
        end as dynamic_is_stale_opportunity,
        current_date() + dynamic_avg_days_to_go_live - lisa.num_days_since_last_stage_change as dynamic_estimated_start_date,
        -- Onboarding estimation dynamic timing logic QA
        case
            when
                dynamic_estimated_start_date is not null
                and naive_start_date < dynamic_estimated_start_date then dynamic_estimated_start_date
            else naive_start_date
        end as dynamic_adjusted_estimated_start_date_no_buffer,
        --
        case
            when lisa.opportunity_type = 'New Business' then 60 + dynamic_estimated_start_date
            else 30 + dynamic_estimated_start_date
        end as dynamic_estimated_start_date_single_buffer,
        case
            when
                dynamic_estimated_start_date_single_buffer is not null
                and naive_start_date < dynamic_estimated_start_date_single_buffer then dynamic_estimated_start_date_single_buffer
            else naive_start_date
        end as dynamic_later_naive_or_estimated_start_date,
        -- Onboarding estimation dynamic timing logic QA
        dynamic_later_naive_or_estimated_start_date as dynamic_adjusted_estimated_start_date_single_buffer,
        --
        coalesce(
            datediff('day', current_date(), dynamic_later_naive_or_estimated_start_date) > 0
            and datediff('day', current_date(), dynamic_later_naive_or_estimated_start_date) <= 30
            and lisa.stage_name not in ('Closed Won', 'Onboarding'), false
        ) as dynamic_is_unrealistic_later_start_date,
        case
            when
                pipeline_class = 'Early Sales Pipeline'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 3 then dateadd('day', 90, current_date())
            when
                pipeline_class = 'Late Sales Pipeline'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 2 then dateadd('day', 60, current_date())
            when
                pipeline_class = 'Signed'
                and datediff('month', current_date(), dynamic_later_naive_or_estimated_start_date) <= 1 then dateadd('day', 30, current_date())
            else dynamic_later_naive_or_estimated_start_date
        end as dynamic_adjusted_estimated_start_date_double_buffer,


        -- Onboarding estimation dynamic quantity logic
        lisa.coalesced_line_item_quantity * dynamic_avg_winrate_6_month as dynamic_adjusted_quantity,
        dynamic_avg_winrate_6_month as dynamic_adjusted_entity_quantity,
        dynamic_adjusted_quantity * lisa.median_net_price as dynamic_mrr
    from
        line_items_stage_analysis as lisa
)

select *
from
    final
