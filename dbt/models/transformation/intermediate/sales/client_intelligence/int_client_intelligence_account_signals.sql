-- int_client_intelligence_account_signals.sql

{{ config(
   materialized = 'table',
   schema = 'sales',
   tags = ['salesforce']
) }}

with account_org as (
    select *
    from {{ ref('stg_deel_public__salesforce_accounts') }}
),

account_users as (
    select *
    from {{ ref('int_account_users') }}
),

/*############################
##       Product Signals    ##
############################*/

--signals that are currently in the Lead Score marked as PQLs
product_signals as (
    select
        case
            when ps.event_category = 'eor_quote_not_accepted_5_days' then 1
            when ps.event_category = 'ic_contract_24m' then 5
            when ps.event_category = 'moderate_risk_misclassification_assessment_result' then 6
            when ps.event_category = 'high_risk_misclassification_assessment_result' then 7
            when ps.event_category = 'temp_eor_quote_opening_entity' then 8
            when ps.event_category = 'ic_contract_18m' then 9 end
            as signal_id,
        ps.event_category,
        ao.organization_id,
        cast(ps.account_user_id as string) as object_id,
        'account_user' as object_type,
        max(ps.event_at)::date as event_date
    from {{ ref('int_account_product_signals') }} as ps
        left join account_org as ao
            on ps.account_id = ao.sf_account_id
    where signal_id is not null
    group by all
),


/*############################
##       Market Signals     ##
############################*/
--Signals from enrichment engine. Only capture signals that are stable and can be incremental
market_signals as (
    select
        2 as signal_id,
        ae.organization_id,
        cast(ae.account_id as string) as object_id,
        'account' as object_type,
        ae.latest_funding_date_enriched as event_date
    from {{ ref('int_account_enriched') }} as ae
    where ae.latest_funding_date_enriched is not null
),


/*############################
##       Account Signals    ##
############################*/
--Internal signals for Organizations
account_signals as (
    select
        3 as signal_id,
        organization_id,
        'opportunity_id' as object_id, --todo add opportunity ID
        'opportunity' as object_type,
        renewal_month as event_date
    from {{ ref('cih_organizations_overview') }}
    where renewal_month is not null
),

--EOR in 2+ Countries Signal
eor_countries as (
    select
        date,
        organization_id,
        count(distinct iff(contract_oid is not null, worker_country, null)) as num_countries
    from {{ ref('int_contract_activity_daily') }}
    where
        is_active_on_date
        and primary_product_code = 'eor'
    group by 1, 2
    having num_countries > 1
),

eor_two_plus_countries as (
    select
        10 as signal_id,
        c.date as event_date,
        c.organization_id,
        cast(c.organization_id as string) as object_id,
        'organization' as object_type,
        c.num_countries,
        -- Get the previous date for the same organization
        lag(c.date, 1) over (partition by c.organization_id order by c.date asc) as previous_date,
        -- Calculate the difference in days between the current and previous date
        datediff('day', lag(c.date, 1) over (partition by c.organization_id order by c.date asc), c.date) as days_since_previous_event
    from eor_countries as c
    qualify days_since_previous_event is null or days_since_previous_event > 1
),


/*############################
##       Lead Signals       ##
############################*/
--Internal signals that we can link back to a lead/contact
lead_signals as (
    select
        4 as signal_id,
        organization_id,
        cast(profile_id as string) as object_id,
        'profile' as object_type,
        created_at::date as event_date
    from {{ ref('int_organization_profiles') }}
),
--source https://docs.google.com/spreadsheets/d/1JtxIQ5i3zh4GyLAjEWWopYjQGEjE92aZRGjkfCfROdo/edit?gid=962202882#gid=962202882

signal_seed as (
    select * from {{ ref('account_signals') }}
),

signal_spine as (
    select
        signal_id,
        organization_id,
        event_date,
        object_id,
        object_type
    from product_signals
    union all
    select
        signal_id,
        organization_id,
        event_date,
        object_id,
        object_type
    from account_signals
    union all
    select
        signal_id,
        organization_id,
        event_date,
        object_id,
        object_type
    from lead_signals
    union all
    select
        signal_id,
        organization_id,
        event_date,
        object_id,
        object_type
    from market_signals
    union all
    select
        signal_id,
        organization_id,
        event_date,
        object_id,
        object_type
    from eor_two_plus_countries

),

final as (

    select
        spine.organization_id,
        spine.event_date,
        spine.object_id,
        spine.object_type,
        seed.* exclude (signal_report_text, signal_report_url),
        coalesce(ip.name, concat(au.account_user_first_name, ' ', au.account_user_last_name), 'no_name') as profile_name,
        coalesce(ao.name, 'no_name') as org_name,
        replace(
            replace(replace(seed.signal_report_text, '${contact_name}', profile_name), '${organization_name}', org_name), '${date}', spine.event_date
        ) as signal_report_text_clean,
        current_date between least(spine.event_date, dateadd(day, seed.valid_num_days, spine.event_date)) and greatest(
            spine.event_date, dateadd(day, seed.valid_num_days, spine.event_date)
        ) as is_valid_today,
        {{ dbt_utils.generate_surrogate_key(['spine.organization_id','spine.signal_id','spine.object_id','spine.event_date']) }} as unique_key
    from signal_spine as spine
        left join signal_seed as seed
            on spine.signal_id = seed.signal_id
        left join account_org as ao
            on spine.organization_id = cast(ao.organization_id as string)
        left join {{ ref('int_profile') }} as ip
            on spine.object_id = cast(ip.profile_id as string)
        left join account_users as au
            on spine.object_id = cast(au.account_user_id as string)
    where spine.organization_id is not null

)

select * from final
