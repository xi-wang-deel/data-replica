-- rpt_int_paid_marketing_abm_conversions

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['daily']
) }}

with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

opportunity_attribution as (
    select
        * exclude (account_name),
        lower(account_name) as account_name
    from {{ ref('int_tmp_attribution') }}
    where
        marketing_program = 'abm'
        and account_name not in ('[not provided]', 'na', 'n/a', '-')
),

-- pre-opportunity attribution
prospect_attribution as (
    select
        * exclude (prospect_company),
        lower(prospect_company) as account_name
    from {{ ref('int_salesforce_prospects') }}
    where
        marketing_program = 'abm'
        and account_name not in ('[not provided]', 'na', 'n/a', '-')
),

-- Aggregate opportunity metrics on the model's grain
opportunity_conversions as (
    select
        touched_at::date as reporting_date,
        marketing_program,
        account_name,
        utm_source as traffic_source,
        utm_campaign as campaign_join_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'marketing_program', 'traffic_source', 'campaign_join_key', 'account_name']) }}
            as unique_key,
        sum(opportunity_multiplier * product_opportunity_multiplier) as opportunities,
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified,
        sum(won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_won,
        sum(pipeline_mrr_generated * sales_qualified * opportunity_multiplier) as pipeline_mrr,
        sum(estimated_arr_forecast * sales_qualified * opportunity_multiplier) as estimated_arr_forecast,
        sum(won_arr * sales_qualified * opportunity_multiplier) as won_arr
    from opportunity_attribution
    group by all
),

-- Aggregate lead metrics on the model's grain
prospect_conversions as (
    select
        prospect_created_at::date as reporting_date,
        marketing_program,
        account_name,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'marketing_program', 'traffic_source', 'campaign_join_key', 'account_name']) }}
            as unique_key,
        count(prospect_id) as prospects,
        count(iff(sales_working_at is not null, prospect_id, null)) as prospects_sales_working,
        count(iff(first_demo_occurred_date is not null, prospect_id, null)) as prospects_demo_occurred,
        count(iff(sales_ready_date is not null, prospect_id, null)) as prospects_sales_ready
    from prospect_attribution
    group by all
),

unioned as (
    select
        account_name,
        marketing_program,
        traffic_source,
        campaign_join_key,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunity_conversions
    group by all

    union all

    select
        account_name,
        marketing_program,
        traffic_source,
        campaign_join_key,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospect_conversions
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        account_name,
        marketing_program,
        traffic_source,
        campaign_join_key,
        min(start_date) as start_date,
        max(end_date) as end_date
    from unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.marketing_program', 'r.traffic_source', 'r.campaign_join_key', 'r.account_name']) }}
            as unique_key,
        d.date as reporting_date,
        r.marketing_program,
        r.traffic_source,
        r.campaign_join_key,
        r.account_name
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.reporting_date,
        ds.marketing_program,
        ds.traffic_source,
        ds.campaign_join_key,
        ds.account_name,
        pc.prospects,
        pc.prospects_sales_ready,
        pc.prospects_sales_working,
        pc.prospects_demo_occurred,
        oc.opportunities,
        oc.opportunities_sales_qualified,
        oc.opportunities_won,
        oc.pipeline_mrr,
        oc.estimated_arr_forecast,
        oc.won_arr
    from
        date_spine as ds
        left join opportunity_conversions as oc
            on ds.unique_key = oc.unique_key
        left join prospect_conversions as pc
            on ds.unique_key = pc.unique_key
)

select * from final
