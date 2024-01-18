-- sales_activities_daily.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set product_codes = [('EOR', 'eor'), ('IC', 'ic'), ('GP', 'gp'), ('SHD', 'shield'),
    ('US Payroll [Embedded]', 'us_payroll')] %}

{% set stages = [('Interest', 'interest'), ('Pre-Qualification', 'pre_qualification'),
    ('Sales Qualified', 'sales_qualified'), ('Evaluation', 'evaluation'),
    ('Proposal \ Negotiation', 'proposal_negotiation'), ('Mutual Agreement', 'mutual_agreement')] %}

with opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

opportunity_line_items as (
    select * from {{ ref('salesforce_opportunity_line_items') }}
),

dates as (
    select * from {{ ref('dim_date') }}
),

opportunities_daily as (
    select * from {{ ref('int_salesforce_opportunities_daily') }}
),

activities as (
    select * from {{ ref('tmp_salesforce_activities') }}
),

-- For each user, generate a date spine with one row for each day since their first opportunity was created
date_user_spine as (
    select distinct
        dates.date as activity_date,
        opportunities.opportunity_owner_id as owner_id
    from
        dates
        inner join opportunities
            on dates.date between opportunities.opportunity_created_at::date and current_date
),

-- Get number of opportunities by created date
opportunities_created as (
    select
        opportunity_created_at::date as activity_date,
        opportunity_owner_id as owner_id,
        count(*) as num_opportunities_created
    from opportunities
    group by 1, 2
),

-- Get number of opportunities by sales qualified date
opportunities_sales_qualified as (
    select
        sales_qualified_date as activity_date,
        opportunity_owner_id as owner_id,
        count(*) as num_opportunities_sales_qualified
    from opportunities
    group by 1, 2
),

-- Get number of won/lost opportunities and ARR forecasts by close date
opportunities_closed as (
    select
        opportunity_close_date as activity_date,
        opportunity_owner_id as owner_id,
        count(case when stage_name = 'Closed Won' then 1 end) as num_opportunities_closed_won,
        count(case when stage_name = 'Closed Lost' then 1 end) as num_opportunities_closed_lost,
        sum(closed_won_arr_forecast) as closed_won_arr_forecast,
        sum(closed_lost_arr_forecast) as closed_lost_arr_forecast,
        sum(realized_revenue) as realized_revenue
    from opportunities
    group by 1, 2
),

-- Get quantity and total price by product code
line_items_aggregated as (
    select
        opportunities.closed_won_date as activity_date,
        opportunities.opportunity_owner_id as owner_id,
        {% for product in product_codes %}
            sum(case
                when opportunity_line_items.product_code = '{{ product.0 }}'
                    then opportunity_line_items.line_item_quantity
            end) as {{ product.1 }}_quantity,
            sum(case
                when opportunity_line_items.product_code = '{{ product.0 }}'
                    then
                        opportunity_line_items.line_item_unit_price
                        * opportunity_line_items.line_item_quantity
            end) as {{ product.1 }}_total_price,
        {% endfor %}
        sum(case
            when opportunity_line_items.product_code like 'PEO-%'
                then opportunity_line_items.line_item_quantity
        end) as peo_quantity,
        sum(case
            when opportunity_line_items.product_code like 'PEO-%'
                then
                    opportunity_line_items.line_item_unit_price
                    * opportunity_line_items.line_item_quantity
        end) as peo_total_price

    from
        opportunity_line_items
        inner join opportunities
            on opportunity_line_items.opportunity_id = opportunities.opportunity_id
    group by 1, 2
),

-- Get activities by date (phone calls, emails, meetings)
activities_aggregated as (
    select
        activity_date,
        activity_owner_id as owner_id,
        count(case when activity_sub_category = 'Call' then 1 end) as num_calls,
        count(case
            when
                activity_sub_category = 'Call'
                and call_duration_seconds is not null then 1
        end) as num_calls_answered,
        count(case when activity_sub_category = 'Email' then 1 end) as num_emails,
        count(case when activity_type = 'Demo' then 1 end) as num_demos,
        count(case when activity_type = 'Meeting' then 1 end) as num_meetings
    from activities
    group by 1, 2
),

-- Get number of opportunities + ARR pipeline in each stage by date
opportunity_stages as (
    select
        opportunities_daily.partition_date as activity_date,
        opportunities_daily.opportunity_owner_id as owner_id,

        {% for stage in stages %}
            count(
                case when opportunities_daily.stage_name = '{{ stage.0 }}' then 1
                end
            ) as num_{{ stage.1 }}_opportunities,
            sum(
                case when opportunities_daily.stage_name = '{{ stage.0 }}' then opportunities.pipeline_arr_generated
                end
            ) as total_{{ stage.1 }}_arr_pipeline
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunities_daily
        inner join opportunities
            on opportunities_daily.opportunity_id = opportunities.opportunity_id
    group by 1, 2
),

final as (
    select
        -- Dates
        date_user_spine.activity_date,

        -- IDs
        date_user_spine.owner_id,

        -- Numerics

        -- Opportunity Actions
        coalesce(opportunities_created.num_opportunities_created, 0) as num_opportunities_created,
        coalesce(opportunities_sales_qualified.num_opportunities_sales_qualified, 0) as num_opportunities_sales_qualified,
        coalesce(opportunities_closed.num_opportunities_closed_won, 0) as num_opportunities_closed_won,
        coalesce(opportunities_closed.num_opportunities_closed_lost, 0) as num_opportunities_closed_lost,

        -- Revenue
        coalesce(opportunities_closed.closed_won_arr_forecast, 0) as closed_won_arr_forecast,
        coalesce(opportunities_closed.closed_lost_arr_forecast, 0) as closed_lost_arr_forecast,
        coalesce(opportunities_closed.realized_revenue, 0) as realized_revenue,

        -- Pipeline
        {% for stage in stages %}
            coalesce(opportunity_stages.num_{{ stage.1 }}_opportunities, 0) as num_{{ stage.1 }}_opportunities,
            coalesce(opportunity_stages.total_{{ stage.1 }}_arr_pipeline, 0) as total_{{ stage.1 }}_arr_pipeline,
        {% endfor %}

        -- Activities
        coalesce(activities_aggregated.num_emails, 0) as num_emails,
        coalesce(activities_aggregated.num_calls, 0) as num_calls,
        coalesce(activities_aggregated.num_calls_answered, 0) as num_calls_answered,
        coalesce(activities_aggregated.num_demos, 0) as num_demos,

        -- Line Items
        {% for product in product_codes %}
            coalesce(line_items_aggregated.{{ product.1 }}_quantity, 0) as {{ product.1 }}_quantity,
            coalesce(line_items_aggregated.{{ product.1 }}_total_price, 0) as {{ product.1 }}_total_price,
        {% endfor %}

        coalesce(line_items_aggregated.peo_quantity, 0) as peo_quantity,
        coalesce(line_items_aggregated.peo_total_price, 0) as peo_total_price

    from
        date_user_spine

        left join opportunities_created
            on
                date_user_spine.activity_date = opportunities_created.activity_date
                and date_user_spine.owner_id = opportunities_created.owner_id

        left join opportunities_sales_qualified
            on
                date_user_spine.activity_date = opportunities_sales_qualified.activity_date
                and date_user_spine.owner_id = opportunities_sales_qualified.owner_id

        left join opportunities_closed
            on
                date_user_spine.activity_date = opportunities_closed.activity_date
                and date_user_spine.owner_id = opportunities_closed.owner_id

        left join activities_aggregated
            on
                date_user_spine.activity_date = activities_aggregated.activity_date
                and date_user_spine.owner_id = activities_aggregated.owner_id

        left join line_items_aggregated
            on
                date_user_spine.activity_date = line_items_aggregated.activity_date
                and date_user_spine.owner_id = line_items_aggregated.owner_id

        left join opportunity_stages
            on
                date_user_spine.activity_date = opportunity_stages.activity_date
                and date_user_spine.owner_id = opportunity_stages.owner_id
)

select * from final
