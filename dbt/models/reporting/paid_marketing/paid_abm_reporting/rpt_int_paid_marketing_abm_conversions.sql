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
        account_name not in ('[not provided]', 'na', 'n/a', '-')
        and sales_qualified_date is not null
),

-- pre-opportunity attribution
prospect_attribution as (
    select
        * exclude (prospect_company),
        lower(prospect_company) as account_name
    from {{ ref('int_salesforce_prospects') }}
    where
        account_name not in ('[not provided]', 'na', 'n/a', '-')
),

-- Aggregate opportunity metrics on the model's grain
opportunities_sales_qualified as (
    select
        sales_qualified_date as reporting_date,
        account_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'account_name']) }} as unique_key,
        sum(opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified,
        sum(pipeline_mrr_generated * opportunity_multiplier) as pipeline_mrr,
        sum(estimated_arr_forecast * opportunity_multiplier) as estimated_arr_forecast
    from opportunity_attribution
    group by all
),

opportunities_won as (
    select
        opportunity_won_date as reporting_date,
        account_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'account_name']) }} as unique_key,
        sum(opportunity_multiplier * product_opportunity_multiplier) as opportunities_won
    from opportunity_attribution
    where opportunity_won_date is not null
    group by all
),

-- Aggregate lead metrics on the model's grain
prospects_sales_ready as (
    select
        sales_ready_date::date as reporting_date,
        account_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'account_name']) }} as unique_key,
        count(prospect_id) as prospects_sales_ready
    from prospect_attribution
    where sales_ready_date is not null
    group by all
),

prospects_sales_working as (
    select
        sales_working_at::date as reporting_date,
        account_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'account_name']) }} as unique_key,
        count(prospect_id) as prospects_sales_working
    from prospect_attribution
    where sales_working_at is not null
    group by all
),

prospects_demo_occurred as (
    select
        first_demo_occurred_date::date as reporting_date,
        account_name,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'account_name']) }} as unique_key,
        count(prospect_id) as prospects_demo_occurred
    from prospect_attribution
    where first_demo_occurred_date is not null
    group by all
),

unioned as (
    select
        account_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunities_sales_qualified
    group by all

    union all

    select
        account_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunities_won
    group by all

    union all

    select
        account_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_sales_ready
    group by all

    union all

    select
        account_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_sales_working
    group by all

    union all

    select
        account_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_demo_occurred
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        account_name,
        min(start_date) as start_date,
        max(end_date) as end_date
    from unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.account_name']) }} as unique_key,
        d.date as reporting_date,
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
        ds.account_name,
        os.opportunities_sales_qualified,
        os.pipeline_mrr,
        os.estimated_arr_forecast,
        ow.opportunities_won,
        psr.prospects_sales_ready,
        psw.prospects_sales_working,
        pdo.prospects_demo_occurred
    from
        date_spine as ds
        left join opportunities_sales_qualified as os
            on ds.unique_key = os.unique_key
        left join opportunities_won as ow
            on ds.unique_key = ow.unique_key
        left join prospects_sales_ready as psr
            on ds.unique_key = psr.unique_key
        left join prospects_sales_working as psw
            on ds.unique_key = psw.unique_key
        left join prospects_demo_occurred as pdo
            on ds.unique_key = pdo.unique_key
)

select * from final
