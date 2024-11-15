-- rpt_account_attribution_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ["salesforce"]
) }}

with
dim_organization as (select * from {{ ref('dim_organization') }}),

dim_date as (select * from {{ ref('dim_date') }}),

int_salesforce_accounts_daily as (select * from {{ ref('int_salesforce_accounts_daily') }}),

salesforce_accounts as (select * from {{ ref('salesforce_accounts') }}),

historical_assignment as (
    select
        do.organization_id,
        do.account_id,
        coalesce(do.account_name, do.name) as company_name,
        --sa.extension_days,
        dd.date,
        coalesce(
            sad.account_owner_id,
            sa.account_owner_id_current,
            lag(sad.account_owner_id, -1) ignore nulls over (partition by do.organization_id order by dd.date),
            sa0.account_owner_id_current
        ) as account_owner_id,
        case
            when sad.account_owner_id is not null then 'Account History'
            when sa.account_owner_id_current is not null then 'Current Date'
            when
                lag(sad.account_owner_id, -1) ignore nulls over (partition by do.organization_id order by dd.date) is not null
                then 'First Attribution'
            else 'Fallback Current'
        end as attribution_rule,
        case
            when sad.ae_territory_designation is not null then sad.ae_territory_designation
            when sa.ae_territory_designation is not null then sa.ae_territory_designation
            when dd.date >= '2024-07-01' and sa0.ae_territory_designation is not null then sa0.ae_territory_designation -- needed as the field was implemented mid month and needed for all of July
            when
                dd.date >= '2024-07-01'
                then lag(sad.ae_territory_designation, -1) ignore nulls over (partition by do.organization_id order by dd.date)
        end as ae_territory_designation
    from dim_organization as do
        left join dim_date as dd
            on
                dd.date >= do.created_date::date
                and dd.date <= current_date
        left join int_salesforce_accounts_daily as sad
            on
                do.organization_id = sad.organization_id
                and dd.date = sad.partition_date
        left join salesforce_accounts as sa
            on
                do.account_id = sa.account_id
                and dd.date = current_date
        left join salesforce_accounts as sa0
            on do.organization_id = sa0.organization_id
)

select * from historical_assignment
qualify (row_number() over (partition by organization_id, date order by date) = 1)
