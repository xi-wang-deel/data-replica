-- int_prm_cfm_countries.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

/*
    Pulling PRM data by country for Jan24 and Feb24 from seed file prm_historical_data.csv
 */

with historical_prm_countries as (
    select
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
        iff(dbt_valid_to is null, true, false) as is_current_data
    from {{ ref('google_sheets_deel__master_country_teams_snapshot') }}
),

/*
    Joining historical data (Jan24 and Feb24) with the snapshot data before any transformation
 */

join_snapshot_historical_data as (
    select * from historical_prm_countries
    union all
    select * from snapshot_prm_cfm_countries
),

/*
    Splitting the list values in prm, prm_back_up and cfm columns in multiples rows
 */

split_emails as (
    select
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

/*
    Pulling information about prms and cfms
 */

deel_employee as (
    select
        deel_profile_id,
        deel_work_email,
        name,
        start_date,
        end_date,
        end_date is null as is_active_now
    from
        {{ ref('int_deel_employees') }}
),


final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ua.country_code', 'ua.deel_work_email', 'ua.manager_type', 'ua.ingested_date']) }} as unique_key,
        de.deel_profile_id,

        -- Strings
        ua.country_code,
        ua.country_name,
        ua.deel_work_email,
        ua.manager_type,
        de.name,

        -- Booleans
        de.end_date is null as is_employee_active_now,
        ua.is_current_data,

        -- Dates
        de.start_date as employee_start_date,
        de.end_date as employee_end_date,
        ua.ingested_date

        -- Timestamps

    from union_all as ua
        left join deel_employee as de
            on ua.deel_work_email = de.deel_work_email
)

select *
from final
