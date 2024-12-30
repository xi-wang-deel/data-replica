-- rpt_product_pipeline_stage_analysis.sql
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['weekly'],
    persist_docs={"relation": true, "columns": true}
) }}

with sales_flow as (
    select distinct
        stage_name_ordered,
        stage_name
    from
        {{ ref('int_salesforce_opportunities') }}
    where
        stage_name_ordered is not null
        and stage_name not in ('Proposal\/Negotiation', 'Closed Lost')
),

salesforce_opportunities_stages as (
    select
        {{ dbt_utils.generate_surrogate_key(['so.opportunity_id', 'sf.stage_name']) }} as primary_key,
        so.opportunity_id,
        so.account_id,
        so.opportunity_name,
        so.opportunity_owner_region,
        so.opportunity_owner_sub_region,
        so.opportunity_owner_segment,
        so.num_products,
        so.product_code_list,
        so.opportunity_type,
        so.opportunity_close_date,
        sf.*
    from
        {{ ref('int_salesforce_opportunities') }} as so
        cross join sales_flow as sf
    where
        so.sales_qualified_date >= dateadd('month', -11, date_trunc('month', current_date()))
        and so.sales_qualified_date <= dateadd('month', -8, date_trunc('month', current_date()))
    group by all
)

select
    sos.*,
    min(isod.partition_date) as reached_stage_date,
    datediff(
        'day',
        reached_stage_date,
        lead(reached_stage_date) over (
            partition by sos.opportunity_id, sos.product_code_list
            order by sos.stage_name_ordered
        )
    ) as days_to_next_stage,
    datediff(
        'day',
        reached_stage_date,
        nth_value(reached_stage_date, 2) from last over (
            partition by sos.opportunity_id, sos.product_code_list
            order by sos.stage_name_ordered
        )
    ) as days_to_onboarding,
    datediff(
        'day',
        reached_stage_date,
        last_value(reached_stage_date) over (
            partition by sos.opportunity_id, sos.product_code_list
            order by sos.stage_name_ordered
        )
    ) as days_to_closed_won
from
    salesforce_opportunities_stages as sos
    left join {{ ref('int_salesforce_opportunities_daily') }} as isod
        on
            isod.opportunity_id = sos.opportunity_id
            and isod.stage_name = sos.stage_name
group by all
