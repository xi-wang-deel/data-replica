--rpt_payspace_monthly_revenue_per_customer_manual.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue',
    tags = ['adhoc']
) }}

with conversion as (-- noqa: PRS
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

payspace_source as (
    select
        agency,
        transyearmonth,
        companyname as company_name,
        --normalizing column inactive
        inactive::string as inactive,
        companygroupid as companygroup_id,
        billingcurrency as billing_currency,
        outsourcecustomer::string as outsource_customer,
        country,
        revenuetype as revenue_type,
        countrycount as country_count,
        companycount as company_count,
        empcount as emp_count,
        amount as original_amount,
        'historic' as source
    from {{ ref('payspace_revenues_historic') }}

    union all

    select
        agency,
        transyearmonth,
        companyname as company_name,
        --normalizing column inactive
        inactive::string as inactive,
        companygroupid as companygroup_id,
        billingcurrency as billing_currency,
        outsourcecustomer::string as outsource_customer,
        country,
        revenuetype as revenue_type,
        countrycount as country_count,
        companycount as company_count,
        empcount as emp_count,
        amount as original_amount,
        'historic' as source
    from {{ ref('payspace_revenues_historic_2') }}

    union all

        select
        agency,
        transyearmonth,
        companyname as company_name,
        --normalizing column inactive
        inactive::string as inactive,
        companygroupid as companygroup_id,
        billingcurrency as billing_currency,
        outsourcecustomer::string as outsource_customer,
        country,
        revenuetype as revenue_type,
        countrycount as country_count,
        companycount as company_count,
        empcount as emp_count,
        amount as original_amount,
        'historic' as source
    from {{ ref('payspace_revenues_historic_3') }}

    union all

    select
        agency,
        transyearmonth,
        companyname as company_name,
        --normalizing column inactive
        inactive::string as inactive,
        companygroupid as companygroup_id,
        billingcurrency as billing_currency,
        outsourcecustomer::string as outsource_customer,
        country,
        revenuetype as revenue_type,
        countrycount as country_count,
        companycount as company_count,
        empcount as emp_count,
        amount as original_amount,
        'additional' as source
    from {{ ref('payspace_revenues_additional') }}
),

payspace as (
    select
        p.*,
        to_date(p.transyearmonth, 'Mon YYYY') as transaction_period,
        fxt.fx_rate_from_forex,
        replace(replace(p.original_amount, 'R', ''), ',', '')::float as amount_in_local_currency,
        --ZAR conversions started later than the earliests inputs of this table. So I'm adding a
        --fixed fx rate for those periods that we'll have it null
        round(amount_in_local_currency / coalesce(fxt.fx_rate_from_forex, 14.19), 2) as amount_in_usd

    from payspace_source as p
        left join conversion as fxt
            on
                fxt.conversion_date = to_date(p.transyearmonth, 'Mon YYYY')
                and fxt.to_currency = 'ZAR'
)

select * from payspace
