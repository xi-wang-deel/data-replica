-- sales_activities_daily.sql

{{ config(
    schema = 'sales',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['bi_daily']
) }}

{% set product_codes = ['eor', 'ic', 'shd', 'gp', 'usp', 'dhr', 'eng', 'peo', 'mob'] %}

{% set stages = [('Interest', 'interest'), ('Pre-Qualification', 'pre_qualification'),
    ('Sales Qualified (Discovery)', 'sales_qualified'), ('Evaluation (Demo)', 'evaluation'),
    ('Proposal \\\ Negotiation', 'proposal_negotiation'), ('Mutual Agreement', 'mutual_agreement'),
    ('Onboarding', 'onboarding')] %}

with opportunities as (
    select * from {{ ref('salesforce_opportunities') }}
),

opportunity_line_items as (
    select *
    from {{ ref('salesforce_opportunity_line_items') }}
),

primary_products as (
    select *
    from {{ ref('stg_seeds_business_units_product_code_mapping') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

dates as (
    select * from {{ ref('dim_date') }}
),

opportunities_daily as (
    select * from {{ ref('int_salesforce_opportunities_daily') }}
),

activities as (
    select * from {{ ref('salesforce_activities') }}
),

line_items_products as (
    select
        opportunity_line_items.opportunity_id,
        primary_products.primary_product_code,
        sum(opportunity_line_items.expected_mrr) as expected_mrr,
        sum(opportunity_line_items.line_item_quantity) as line_item_quantity
    from
        opportunity_line_items
        inner join primary_products
            on opportunity_line_items.product_code = primary_products.domain_product_name
    group by 1, 2
),

-- For each user, generate a date spine with one row for each day since their first opportunity was created
date_user_spine as (
    select distinct
        dates.date as activity_date,
        opportunities.opportunity_owner_id as owner_id
    from
        dates
        inner join opportunities
            on dates.date between opportunities.opportunity_created_at::date and current_date + 365
),

-- Get number of opportunities by created date
opportunities_created as (
    select
        opportunity_created_at::date as activity_date,
        opportunity_owner_id_opportunity_creation as owner_id,
        count(*) as num_opportunities_created,
        count(case
            when qualifying_source_type in ('Inbound', 'Other', 'Existing Business')
                then 1
        end) as num_opportunities_inbound_qualified,
        count(case
            when qualifying_source_type = 'Outbound' and qualifying_source_category like '%SDR%'
                then 1
        end) as num_opportunities_sdr_qualified,
        count(case
            when qualifying_source_type = 'Outbound' and qualifying_source_category like '%AE%'
                then 1
        end) as num_opportunities_ae_qualified,
        count(case when qualifying_source_type = 'Partner' then 1 end) as num_opportunities_partner_qualified,
        count(case when sales_qualified_date is not null then 1 end) as num_opportunities_sales_qualified,
        sum(pipeline_arr_generated) as arr_pipeline_generated,
        count(case when stage_name = 'Closed Won' then 1 end) as num_opportunities_closed_won_by_creation_date,
        count(case when stage_name = 'Closed Lost' then 1 end) as num_opportunities_closed_lost_by_creation_date,
        {% for stage in stages %}
            count(
                case when stage_name = '{{ stage.0 }}' then 1
                end
            ) as num_opportunities_in_{{ stage.1 }}_by_creation_date
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunities
    group by 1, 2
),

-- Get number of accounts by account creation date
accounts_created as (
    select
        accounts.account_created_at::date as activity_date,
        accounts.account_owner_id as owner_id,
        count(*) as num_accounts_created
    from
        accounts
    group by 1, 2
),

-- Get number of contacts by account creation date (attributed to Account Owner)
contacts_created as (
    select
        contacts.contact_created_at::date as activity_date,
        accounts.account_owner_id as owner_id,
        count(*) as num_contacts_created
    from
        contacts
        inner join accounts
            on contacts.account_id = accounts.account_id
    group by 1, 2
),

-- Get number of won/lost opportunities and ARR forecasts by close date
opportunities_closed as (
    select
        opportunity_close_date as activity_date,
        opportunity_owner_id as owner_id,
        count(case when stage_name = 'Closed Won' then 1 end) as num_opportunities_closed_won,
        count(case when stage_name = 'Closed Lost' then 1 end) as num_opportunities_closed_lost,
        count(distinct case when stage_name = 'Closed Won' then account_id end) as num_accounts_closed_won,
        count(*) as num_opportunities_due_to_close,
        count(case when stage_name not in ('Closed Won', 'Closed Lost') then 1 end) as num_opportunities_not_yet_closed,
        sum(closed_won_arr_forecast) / 12 as mrr_closed_won,
        sum(closed_lost_arr_forecast) / 12 as mrr_closed_lost,
        sum(pipeline_arr_open) / 12 as mrr_pipeline_not_closed,
        sum(realized_revenue) as realized_revenue,
        sum(datediff(days, opportunity_created_at, opportunity_close_date)) as total_sales_cycle_days,
        {% for stage in stages %}
            count(
                case when stage_name = '{{ stage.0 }}' then 1
                end
            ) as num_opportunities_in_{{ stage.1 }}_by_close_date
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunities
    group by 1, 2
),

-- Get quantity and total price by product code
line_items_aggregated as (
    select
        opportunities.opportunity_close_date as activity_date,
        opportunities.opportunity_owner_id as owner_id,
        {% for product in product_codes %}
            sum(case
                when
                    line_items_products.primary_product_code = '{{ product }}'
                    and opportunities.stage_name not in ('Closed Won', 'Closed Lost')
                    then
                        line_items_products.expected_mrr
            end) as {{ product }}_mrr_pipeline_not_closed,

            sum(
                case
                    when line_items_products.primary_product_code = '{{ product }}'
                        then
                            line_items_products.expected_mrr
                            * opportunities.win_probability
                end
            ) as {{ product }}_mrr_pipeline_expected_to_close,

            sum(case
                when
                    line_items_products.primary_product_code = '{{ product }}'
                    and opportunities.stage_name = 'Closed Won'
                    then
                        line_items_products.expected_mrr
            end) as {{ product }}_mrr_closed_won,

            sum(case
                when
                    line_items_products.primary_product_code = '{{ product }}'
                    and opportunities.stage_name = 'Closed Lost'
                    then
                        line_items_products.expected_mrr
            end) as {{ product }}_mrr_closed_lost,

            sum(case
                when
                    line_items_products.primary_product_code = upper('{{ product }}')
                    and opportunities.stage_name = 'Closed Won'
                    then
                        line_items_products.line_item_quantity
            end) as {{ product }}_quantity_closed_won,

            count(distinct case
                when
                    line_items_products.primary_product_code = upper('{{ product }}')
                    and opportunities.stage_name = 'Closed Won'
                    then
                        opportunities.account_id
            end) as {{ product }}_logos_closed_won

            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from
        line_items_products
        inner join opportunities
            on line_items_products.opportunity_id = opportunities.opportunity_id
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
        count(case
            when activity_sub_category = 'Email' and subject not like '[Outreach] [Email] [In]%'
                then 1
        end) as num_emails_sent,
        count(case when subject like '[Outreach] [Email] [Out]%' then 1 end) as num_emails_sent_outreach,
        count(case when subject like '[Outreach] [Email] [In]%' then 1 end) as num_emails_responded_outreach,
        count(case when subject like '[Outreach] [Call]%' then 1 end) as num_calls_outreach,
        count(case
            when
                subject like '[Outreach] [Call]%'
                and call_duration_seconds is not null then 1
        end) as num_calls_answered_outreach,
        count(case when subject like '[Outreach] [Call]%[Left Voicemail]%' then 1 end) as num_calls_voicemail_outreach,
        count(case when subject like '[Gong%' then 1 end) as num_calls_gong,
        count(case when subject like '[Gong%Left Voicemail%' then 1 end) as num_calls_voicemail_gong,
        count(case when activity_type = 'Demo' then 1 end) as num_demos,
        count(case when activity_type = 'Meeting' then 1 end) as num_meetings,
        count(case when activity_type = 'Meeting' and is_no_show then 1 end) as num_meetings_no_show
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
                end / 12
            ) as mrr_in_{{ stage.1 }}_pipeline
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunities_daily
        inner join opportunities
            on opportunities_daily.opportunity_id = opportunities.opportunity_id
    group by 1, 2
),

product_pipeline as (
    select
        opportunities_daily.partition_date as activity_date,
        opportunities_daily.opportunity_owner_id as owner_id,

        {% for product in product_codes %}
            count(
                case
                    when
                        opportunities_daily.stage_name not in ('Closed Lost', 'Closed Won')
                        and line_items_products.primary_product_code = '{{ product }}' then 1
                end
            ) as num_{{ product }}_opportunities_pipeline,
            sum(
                case
                    when
                        opportunities_daily.stage_name not in ('Closed Lost', 'Closed Won')
                        and line_items_products.primary_product_code = '{{ product }}' then line_items_products.expected_mrr
                end
            ) as mrr_{{ product }}_pipeline
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from opportunities_daily
        inner join opportunities
            on opportunities_daily.opportunity_id = opportunities.opportunity_id
        inner join line_items_products
            on opportunities_daily.opportunity_id = line_items_products.opportunity_id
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
        coalesce(opportunities_created.num_opportunities_inbound_qualified, 0) as num_opportunities_inbound_qualified,
        coalesce(opportunities_created.num_opportunities_sdr_qualified, 0) as num_opportunities_sdr_qualified,
        coalesce(opportunities_created.num_opportunities_ae_qualified, 0) as num_opportunities_ae_qualified,
        coalesce(opportunities_created.num_opportunities_partner_qualified, 0) as num_opportunities_partner_qualified,
        coalesce(opportunities_created.num_opportunities_sales_qualified, 0) as num_opportunities_sales_qualified,
        coalesce(opportunities_created.arr_pipeline_generated, 0) as arr_pipeline_generated,
        coalesce(opportunities_closed.num_opportunities_closed_won, 0) as num_opportunities_closed_won,
        coalesce(opportunities_closed.num_opportunities_closed_lost, 0) as num_opportunities_closed_lost,
        coalesce(opportunities_closed.num_accounts_closed_won, 0) as num_accounts_closed_won,
        coalesce(opportunities_closed.num_opportunities_due_to_close, 0) as num_opportunities_due_to_close,
        coalesce(opportunities_closed.num_opportunities_not_yet_closed, 0) as num_opportunities_not_yet_closed,
        coalesce(opportunities_closed.total_sales_cycle_days, 0) as total_sales_cycle_days,

        -- Accounts
        coalesce(accounts_created.num_accounts_created, 0) as num_accounts_created,
        coalesce(contacts_created.num_contacts_created, 0) as num_contacts_created,

        -- Revenue
        coalesce(opportunities_closed.mrr_closed_won, 0) as mrr_closed_won,
        coalesce(opportunities_closed.mrr_closed_lost, 0) as mrr_closed_lost,
        coalesce(opportunities_closed.realized_revenue, 0) as realized_revenue,

        -- Pipeline
        {% for stage in stages %}
            coalesce(opportunities_created.num_opportunities_in_{{ stage.1 }}_by_creation_date, 0)
                as num_opportunities_in_{{ stage.1 }}_by_creation_date,
            coalesce(opportunities_closed.num_opportunities_in_{{ stage.1 }}_by_close_date, 0)
                as num_opportunities_in_{{ stage.1 }}_by_close_date,
            coalesce(opportunity_stages.num_{{ stage.1 }}_opportunities, 0) as num_{{ stage.1 }}_opportunities,
            coalesce(opportunity_stages.mrr_in_{{ stage.1 }}_pipeline, 0) as mrr_in_{{ stage.1 }}_pipeline,
        {% endfor %}

        -- Activities
        coalesce(activities_aggregated.num_emails_sent, 0) as num_emails_sent,
        coalesce(activities_aggregated.num_calls, 0) as num_calls,
        coalesce(activities_aggregated.num_calls_answered, 0) as num_calls_answered,
        coalesce(activities_aggregated.num_emails_sent_outreach, 0) as num_emails_sent_outreach,
        coalesce(activities_aggregated.num_emails_responded_outreach, 0) as num_emails_responded_outreach,
        coalesce(activities_aggregated.num_calls_outreach, 0) as num_calls_outreach,
        coalesce(activities_aggregated.num_calls_answered_outreach, 0) as num_calls_answered_outreach,
        coalesce(activities_aggregated.num_calls_voicemail_outreach, 0) as num_calls_voicemail_outreach,
        coalesce(activities_aggregated.num_calls_gong, 0) as num_calls_gong,
        coalesce(activities_aggregated.num_calls_voicemail_gong, 0) as num_calls_voicemail_gong,
        coalesce(activities_aggregated.num_demos, 0) as num_demos,
        coalesce(activities_aggregated.num_meetings, 0) as num_meetings,
        coalesce(activities_aggregated.num_meetings_no_show, 0) as num_meetings_no_show,

        -- Line Items
        {% for product in product_codes %}
            coalesce(line_items_aggregated.{{ product }}_mrr_pipeline_not_closed, 0)
                as {{ product }}_mrr_pipeline_not_closed,
            coalesce(line_items_aggregated.{{ product }}_mrr_pipeline_expected_to_close, 0)
                as {{ product }}_mrr_pipeline_expected_to_close,
            coalesce(line_items_aggregated.{{ product }}_mrr_closed_won, 0) as {{ product }}_mrr_closed_won,
            coalesce(line_items_aggregated.{{ product }}_mrr_closed_lost, 0) as {{ product }}_mrr_closed_lost,
            coalesce(line_items_aggregated.{{ product }}_quantity_closed_won, 0) as {{ product }}_quantity_closed_won,
            coalesce(line_items_aggregated.{{ product }}_logos_closed_won, 0) as {{ product }}_logos_closed_won,
            coalesce(product_pipeline.num_{{ product }}_opportunities_pipeline, 0) as num_{{ product }}_opportunities_pipeline,
            coalesce(product_pipeline.mrr_{{ product }}_pipeline, 0) as mrr_{{ product }}_pipeline
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}


    from
        date_user_spine

        left join opportunities_created
            on
                date_user_spine.activity_date = opportunities_created.activity_date
                and date_user_spine.owner_id = opportunities_created.owner_id

        left join accounts_created
            on
                date_user_spine.activity_date = accounts_created.activity_date
                and date_user_spine.owner_id = accounts_created.owner_id

        left join contacts_created
            on
                date_user_spine.activity_date = contacts_created.activity_date
                and date_user_spine.owner_id = contacts_created.owner_id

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

        left join product_pipeline
            on
                date_user_spine.activity_date = product_pipeline.activity_date
                and date_user_spine.owner_id = product_pipeline.owner_id
)

select
    {{ dbt_utils.generate_surrogate_key(['activity_date', 'owner_id']) }} as unique_key,
    *
from final
