-- int_deel_master_country_teams.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with prm_cfm_countries as (
    select
        data_ingested_at,
        country_code,
        country_name,
        region,
        sub_region,
        prm,
        prm_back_up,
        cfm
    from {{ ref('stg_google_sheets_deel__master_country_teams') }}
),

split_emails as (
    select
        pcc.country_code,
        trim(p.value::string) as prm_email,
        trim(pb.value::string) as prm_backup_email,
        trim(c.value::string) as cfm_email
    from
        prm_cfm_countries as pcc,
        lateral split_to_table(iff(pcc.prm is null, '', pcc.prm), ',') as p,
        lateral split_to_table(iff(pcc.prm_back_up is null, '', pcc.prm_back_up), ',') as pb,
        lateral split_to_table(iff(pcc.cfm is null, '', pcc.cfm), ',') as c
),

distinct_prm as (
    select distinct
        'prm' as manager_type,
        country_code,
        prm_email as deel_work_email
    from split_emails
),

distinct_prm_backup as (
    select distinct
        'prm_backup' as manager_type,
        country_code,
        prm_backup_email as deel_work_email
    from split_emails
),

distinct_cfm as (
    select distinct
        'cfm' as manager_type,
        country_code,
        cfm_email as deel_work_email
    from split_emails
),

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
        {{ dbt_utils.generate_surrogate_key(['pcc.country_code', 'ua.deel_work_email', 'ua.manager_type']) }} as unique_key,
        de.deel_profile_id,

        -- Strings
        pcc.country_code,
        pcc.country_name,
        pcc.region,
        pcc.sub_region,
        ua.deel_work_email,
        ua.manager_type,
        de.name,

        -- Booleans
        de.end_date is null as is_active_now,

        -- Dates
        de.start_date,
        de.end_date,

        -- Timestamps
        pcc.data_ingested_at

    from prm_cfm_countries as pcc
        left join union_all as ua
            on pcc.country_code = ua.country_code
        left join deel_employee as de
            on ua.deel_work_email = de.deel_work_email
)

select *
from final
