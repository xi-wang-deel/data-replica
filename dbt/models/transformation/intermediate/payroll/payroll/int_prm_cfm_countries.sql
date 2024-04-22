-- int_prm_cfm_countries.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with date as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('dim_date') }}
    where
        date >= '2024-03-01' --historical data from seed file ends in Feb-24
        and date <= current_date()
),

/*
    Pulling PRM data by country for Mar-24 onwards from the snapshot model
 */

snapshot_prm_cfm_countries as (
    select
        data_ingested_at::date as ingested_date,
        country_code,
        country_name,
        prm,
        prm_back_up,
        cfm,
        dbt_valid_from,
        dbt_valid_to
    from {{ ref('google_sheets_deel__master_country_teams_snapshot') }}
),

/*
    Transforming the snapshot data to get one row per month
 */

snapshot_per_month as (
    select
        date.date_month,
        snapshot.ingested_date,
        snapshot.country_code,
        snapshot.country_name,
        snapshot.prm,
        snapshot.prm_back_up,
        snapshot.cfm,
        iff(snapshot.dbt_valid_to is null and date.date_month = date_trunc('month', current_date()), true, false) as is_current_data
    from date
        inner join snapshot_prm_cfm_countries as snapshot
            on
                month(date.date_month) between month(snapshot.dbt_valid_from) and month(coalesce(snapshot.dbt_valid_to, current_date()))
                and year(date.date_month) between year(snapshot.dbt_valid_from) and year(coalesce(snapshot.dbt_valid_to, current_date()))
),

/*
    Pulling PRM data by country for Jan24 and Feb24 from seed file prm_historical_data.csv
 */

historical_prm_countries as (
    select
        date_trunc('month', date) as date_month,
        date as ingested_date,
        country_code,
        country_name,
        replace(prm, '-', ',') as prm,
        replace(prm_back_up, '-', ',') as prm_back_up,
        replace(cfm, '-', ',') as cfm,
        false as is_current_data
    from {{ ref('prm_historical_data') }}
),

/*
    Joining historical data (Jan24 and Feb24) with the snapshot data before any transformation
 */

join_snapshot_historical_data as (
    select * from historical_prm_countries
    union all
    select * from snapshot_per_month
),

/*
    Splitting the list values in prm, prm_back_up and cfm columns in multiples rows
 */

split_emails as (
    select
        jd.date_month,
        jd.ingested_date,
        jd.country_code,
        jd.country_name,
        jd.is_current_data,
        trim(p.value::string) as prm_email,
        trim(pb.value::string) as prm_backup_email,
        trim(c.value::string) as cfm_email
    from
        join_snapshot_historical_data as jd,
        lateral split_to_table(iff(jd.prm is null, '', jd.prm), ',') as p,
        lateral split_to_table(iff(jd.prm_back_up is null, '', jd.prm_back_up), ',') as pb,
        lateral split_to_table(iff(jd.cfm is null, '', jd.cfm), ',') as c
),

/*
    Getting the unique list of prm, prm_back_up and cfm per data ingested and country
 */

distinct_prm as (
    select distinct
        'prm' as manager_type,
        date_month,
        ingested_date,
        country_code,
        country_name,
        iff(prm_email = '', 'country_without_prm', prm_email) as deel_work_email,
        is_current_data
    from split_emails
),

distinct_prm_backup as (
    select distinct
        'prm_backup' as manager_type,
        date_month,
        ingested_date,
        country_code,
        country_name,
        iff(prm_backup_email = '', 'country_without_prm_backup', prm_backup_email) as deel_work_email,
        is_current_data
    from split_emails
),

distinct_cfm as (
    select distinct
        'cfm' as manager_type,
        date_month,
        ingested_date,
        country_code,
        country_name,
        iff(cfm_email = '', 'country_without_cfm', cfm_email) as deel_work_email,
        is_current_data
    from split_emails
),

/*
    Union of all distinct CTEs
 */

union_all as (
    select * from distinct_prm
    union all
    select * from distinct_prm_backup
    union all
    select * from distinct_cfm
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ua.country_code', 'ua.deel_work_email', 'ua.manager_type', 'ua.ingested_date']) }} as unique_key,

        -- Strings
        ua.country_code,
        ua.country_name,
        ua.deel_work_email,
        ua.manager_type,

        -- Booleans
        ua.is_current_data,

        -- Dates
        ua.date_month,
        ua.ingested_date

        -- Timestamps

    from union_all as ua
)

select *
from final
