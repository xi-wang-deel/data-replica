-- rpt_credit_owner_meta_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['daily']
) }}

with
hris_profiles as (select * from {{ source('deel_public','hris_profiles') }}),

hris_profile_static as (select * from {{ source('deel_public','hris_profile_static') }}),

salesforce_users as (select * from {{ ref('salesforce_users_daily') }}),

salesforce_current as (select * from {{ ref('salesforce_users') }}),

--- this gives the current maanger details, not historic
deelhr_static as (
    select distinct
        hp.work_email,
        manager_information.work_email as manager_email,
        hps.job_title
    from hris_profiles as hp
        left join hris_profile_static as hps
            on hp.id = hps.hris_profile_id
        inner join hris_profiles as manager_information
            on hps.direct_manager_id = manager_information.id
    where
        hp.organization_id = 3536
        and hp.work_email is not null
    qualify row_number() over (partition by hp.work_email order by hp.created_at desc) = 1
),

current_user_assignment as (

    select
        user_id,
        manager_id,
        name,
        email,
        title,
        country,
        region,
        sub_region,
        region_tier,
        role,
        team,
        manager,
        segment,
        partition_date
    from salesforce_users

    union all

    select
        user_id,
        manager_id,
        name,
        email,
        title,
        country,
        region,
        sub_region,
        region_tier,
        role,
        team,
        manager,
        segment,
        current_date() as partition_date
    from salesforce_current
),

final as (
    select
        su.partition_date,
        su.user_id,
        su.segment,
        su.region,
        su.sub_region,
        su.team as owner_team,
        su.name as owner_name,
        su.email as owner_email,
        su.manager as owner_manager_sfdc,
        m.manager_email as owner_current_manager_email_deelhr,
        su.role as credited_owner_job_title,
        case
            when su.role = 'Global Workforce Consultant' then 'Expansion'
            when su.role = 'Account Executive' then 'New Business'
            when (
                su.role in ('Head of Sales', 'Account Executive (Hybrid)', 'Country Leader')
                or su.role like any ('Team Lead, %', 'Manager, %', ' Director, %')
            )
                then 'Both' -- this needed as there are roles that should not be credited at all e.g. Sales Engineer
        end as crediting_role,
        case
            when su.segment in ('ENT', 'STRATEGIC', 'ENT;MM;SMB', 'ALL')
                then 180
            when su.segment in ('MM', 'MM;SMB')
                then 120
            when
                su.segment = 'SMB'
                and upper(su.team) in (
                    'SALES NAM',
                    'SALES UKI',
                    'SALES DACH',
                    'SALES NORDICS',
                    'SALES FRANCE',
                    'SALES ISRAEL & UAE',
                    'SALES KOREA',
                    'SALES CHINA',
                    'SALES HONG KONG',
                    'SALES ANZ'
                )
                then 60
            when su.segment in ('SMB', 'Scale')
                then 90
        end as crediting_window_length_days,
        true as is_primary_territory -- this is true for now until we have the field added to Salesforce
    from current_user_assignment as su
        left join deelhr_static as m
            on su.email = m.work_email
)

select * from final
