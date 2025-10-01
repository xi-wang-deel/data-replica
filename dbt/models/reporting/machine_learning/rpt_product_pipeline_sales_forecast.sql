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

with buffer_raw_data as (
    select *
    from
        values
        ('Pre-Qualification', 120, 150, 180),
        ('Sales Qualified (Discovery)', 90, 120, 150),
        ('Evaluation (Demo)', 90, 120, 150),
        ('Proposal \\ Negotiation', 60, 90, 120),
        ('Mutual Agreement', 30, 90, 120),
        ('Onboarding', 0, 0, 0),
        ('Closed Won', 0, 0, 0)
            as t (stage_name, smb, mm, ent)
),

buffer_values as (
    select
        stage_name,
        'SMB' as segment,
        smb as buffer_value
    from buffer_raw_data
    union all
    select
        stage_name,
        'MM' as segment,
        mm as buffer_value
    from buffer_raw_data
    union all
    select
        stage_name,
        'ENT' as segment,
        ent as buffer_value
    from buffer_raw_data
),

dim_organization as (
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
        avg(days_to_activation) as avg_days_to_activation,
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

implementation_by_segment_base as (
    select
        cs.*,
        o.account_owner_segment,
        coalesce(o.account_owner_segment, 'no_segment_attributed') as segment_modified,
        datediff(day, cs.active_date, cs.actual_go_live_date) as implementation_duration
    from {{ ref('cs_onboarding') }} as cs
        left join {{ ref('dim_organization') }} as o
            on cs.organization_id = o.organization_id
    where
        cs.success_plan_type = 'GP'
        and cs.success_plan_status not in ('Cancelled', 'Handoff', 'False Handoff')
        and cs.actual_go_live_date >= dateadd(month, -6, current_date)
),

implementation_by_segment as (
    select
        segment_modified,
        avg(implementation_duration) as avg_implementation_duration,
        count(*) as num_total_opportunities
    from implementation_by_segment_base
    group by 1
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
        coalesce(do.company_segment, 'no_segment_attributed') as segment_modified,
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
        sum(sabr.avg_days_to_activation * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_activation,
        sum(sabr.avg_days_to_go_live * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities) as avg_days_to_go_live,
        sum(ibs.avg_implementation_duration * ibs.num_total_opportunities) / sum(ibs.num_total_opportunities) as avg_implementation_duration,
        case
            when lij.stage_name in ('Onboarding', 'Closed Won') then 1
            else sum(sabr.winrate_6_month * sabr.num_total_opportunities) / sum(sabr.num_total_opportunities)
        end as avg_winrate_6_month
    from line_items_joined as lij
        left join implementation_by_segment as ibs
            on lij.segment_modified = ibs.segment_modified
        left join stage_analysis_by_region as sabr
            on (
                lij.opportunity_type = sabr.opportunity_type
                and lij.stage_name = sabr.stage_name
                and (
                    (
                        lij.line_item_region = sabr.opportunity_owner_region
                        and lij.product_code_list = sabr.product_code_list
                        and sabr.num_total_opportunities >= 20
                    )
                    or (
                        sabr.opportunity_owner_region = 'GLOBAL'
                        and (
                            (
                                -- enough product code data
                                lij.product_code_list = sabr.product_code_list
                                and sabr.num_total_opportunities >= 20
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

gld_estimation as (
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

        -- num days estimated to onboarding hard coded
        case
            when lisa.segment = 'ENT'
                then (
                    case
                        when lisa.stage_name = 'Pre-Qualification' then 210
                        when lisa.stage_name = 'Sales Qualified (Discovery)' then 180
                        when lisa.stage_name = 'Evaluation (Demo)' then 150
                        when lisa.stage_name = 'Proposal \\ Negotiation' then 120
                        when lisa.stage_name = 'Mutual Agreement' then 60
                        when lisa.stage_name = 'Onboarding' then 0
                        when lisa.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when lisa.stage_name = 'Pre-Qualification' then 175
                    when lisa.stage_name = 'Sales Qualified (Discovery)' then 150
                    when lisa.stage_name = 'Evaluation (Demo)' then 125
                    when lisa.stage_name = 'Proposal \\ Negotiation' then 100
                    when lisa.stage_name = 'Mutual Agreement' then 40
                    when lisa.stage_name = 'Onboarding' then 0
                    when lisa.stage_name = 'Closed Won' then 0
                end
            )
        end as num_days_estimated_to_onboarding_hard_coded,

        -- num days estimated to implementation hard coded
        case
            when lisa.segment = 'ENT' then 120
            else 100
        end as num_days_estimated_implementation_hard_coded,

        --  num days estimated to onboarding dynamic
        lisa.avg_days_to_onboarding as num_days_estimated_to_onboarding_dynamic,
        -- num days estimated to implementation dynamic
        lisa.avg_implementation_duration as num_days_estimated_implementation_dynamic,


        -- switch1: estimated start date hard coded
        current_date() + num_days_estimated_to_onboarding_hard_coded + num_days_estimated_implementation_hard_coded as estimated_gld_hard_coded,
        -- switch1: estimated start date dynamic
        current_date() + num_days_estimated_to_onboarding_dynamic + num_days_estimated_implementation_dynamic as estimated_gld_dynamic,


        -- switch2: naive GLD
        case
            when
                lisa.stage_name in ('Mutual Agreement', 'Onboarding', 'Closed Won')
                then coalesce(lisa.order_form_start_date, lisa.opportunity_close_date)
            else lisa.opportunity_close_date
        end as naive_gld,
        -- switch2: later_naive_or_estimated_GLD hard coded
        case
            when
                estimated_gld_hard_coded is not null
                and naive_gld < estimated_gld_hard_coded then estimated_gld_hard_coded
            else naive_gld
        end as later_naive_or_estimated_gld_hard_coded,
        -- switch2: later_naive_or_estimated_GLD dynamic
        case
            when
                estimated_gld_dynamic is not null
                and naive_gld < estimated_gld_dynamic then estimated_gld_dynamic
            else naive_gld
        end as later_naive_or_estimated_gld_dynamic,

        case
            when lisa.stage_name in ('Onboarding', 'Closed Won') then 1
            when lisa.product_code_list like '%gp%'
                then
                    case lisa.stage_name
                        when 'Sales Qualified (Discovery)' then 0.0371
                        when 'Evaluation (Demo)' then 0.0811
                        when 'Proposal \\ Negotiation' then 0.2116
                        when 'Mutual Agreement' then 0.61
                    end
            when lisa.product_code_list like '%eor%'
                then
                    case lisa.stage_name
                        when 'Sales Qualified (Discovery)' then 0.1642
                        when 'Evaluation (Demo)' then 0.2070
                        when 'Proposal \\ Negotiation' then 0.3727
                        when 'Mutual Agreement' then 0.7667
                    end
        end as winrate,
        lisa.coalesced_line_item_quantity * winrate as adjusted_quantity,
        winrate as adjusted_entity_quantity,
        adjusted_quantity * lisa.median_net_price as mrr,
        lisa.avg_winrate_6_month as dynamic_avg_winrate_6_month,


        -- Onboarding estimation dynamic quantity logic
        lisa.coalesced_line_item_quantity * dynamic_avg_winrate_6_month as dynamic_adjusted_quantity,
        dynamic_avg_winrate_6_month as dynamic_adjusted_entity_quantity,
        dynamic_adjusted_quantity * lisa.median_net_price as dynamic_mrr,

        case
            when lisa.segment = 'ENT'
                then (
                    case
                        when lisa.stage_name = 'Pre-Qualification' then 30
                        when lisa.stage_name = 'Sales Qualified (Discovery)' then 30
                        when lisa.stage_name = 'Evaluation (Demo)' then 30
                        when lisa.stage_name = 'Proposal \\ Negotiation' then 60
                        when lisa.stage_name = 'Mutual Agreement' then 60
                        when lisa.stage_name = 'Onboarding' then 60
                        when lisa.stage_name = 'Closed Won' then 0
                    end
                )
            else (
                case
                    when lisa.stage_name = 'Pre-Qualification' then 25
                    when lisa.stage_name = 'Sales Qualified (Discovery)' then 25
                    when lisa.stage_name = 'Evaluation (Demo)' then 25
                    when lisa.stage_name = 'Proposal \\ Negotiation' then 50
                    when lisa.stage_name = 'Mutual Agreement' then 50
                    when lisa.stage_name = 'Onboarding' then 60
                    when lisa.stage_name = 'Closed Won' then 0
                end
            )
        end as hardcoded_days_estimated_in_stage,

        case
            when lisa.stage_name in ('Closed Won', 'Onboarding') then false
            when lisa.num_days_since_last_stage_change > hardcoded_days_estimated_in_stage * 2 then true
            else false
        end as hardcoded_is_stale_opportunity,

        lisa.avg_days_to_next_stage as dynamic_avg_days_to_next_stage,
        lisa.avg_days_to_onboarding as dynamic_avg_days_to_onboarding,
        lisa.avg_days_to_go_live as dynamic_avg_days_to_go_live,

        case
            when lisa.stage_name in ('Closed Won', 'Onboarding') then false
            when lisa.num_days_since_last_stage_change > dynamic_avg_days_to_next_stage * 2 then true
            else false
        end as dynamic_is_stale_opportunity


    from
        line_items_stage_analysis as lisa
),

buffer_application as (
    select
        e.*,
        bv.buffer_value,

        -- switch3: later_naive_or_estimated_GLD hard coded buffer
        case
            when e.later_naive_or_estimated_gld_hard_coded is null then null
            else greatest(dateadd(day, coalesce(bv.buffer_value, 0), current_date), e.later_naive_or_estimated_gld_hard_coded)
        end as later_naive_or_estimated_gld_hard_coded_buffer,
        -- switch3: later_naive_or_estimated_GLD hard coded no buffer
        e.later_naive_or_estimated_gld_hard_coded as later_naive_or_estimated_gld_hard_coded_no_buffer,

        -- switch3: later_naive_or_estimated_GLD dynamic buffer
        case
            when e.later_naive_or_estimated_gld_dynamic is null then null
            else greatest(dateadd(day, coalesce(bv.buffer_value, 0), current_date), e.later_naive_or_estimated_gld_dynamic)
        end as later_naive_or_estimated_gld_dynamic_buffer,
        -- switch3: later_naive_or_estimated_GLD dynamic no buffer
        e.later_naive_or_estimated_gld_dynamic as later_naive_or_estimated_gld_dynamic_no_buffer,

        -- switch3: later_naive_or_estimated_GLD dynamic buffer
        case
            when e.naive_gld is null then null
            else greatest(dateadd(day, coalesce(bv.buffer_value, 0), current_date), e.naive_gld)
        end as naive_gld_buffer,
        -- switch3: later_naive_or_estimated_GLD dynamic no buffer
        e.naive_gld as naive_gld_no_buffer

    from gld_estimation as e
        left join buffer_values as bv
            on e.segment = bv.segment and e.stage_name = bv.stage_name
),

expected_mrr as (
    select
        line_item_id,
        expected_mrr
    from {{ ref('int_salesforce_opportunity_line_items') }}
    where product_code = 'GP'
),

final as (
    select
        b.*,
        b.dynamic_adjusted_entity_quantity * m.expected_mrr as expected_mrr
    from buffer_application as b
        left join expected_mrr as m
            on b.line_item_id = m.line_item_id
)


select *
from
    final
