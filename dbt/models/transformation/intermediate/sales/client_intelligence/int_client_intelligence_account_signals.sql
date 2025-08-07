-- int_client_intelligence_account_signals.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['salesforce'],
) }}

with account_org as (
    select *
    from {{ ref('stg_deel_public__salesforce_accounts') }}
),

account_users as (
    select *
    from {{ ref('int_account_users') }}
),

product_signals as (
    select distinct
        1 as signal_id,
        ao.organization_id,
        cast(account_user_id as string) as object_id,
        'account_user' as object_type,
        max(ps.event_at)::date as event_date
    from {{ ref('int_account_product_signals') }} as ps
        left join account_org as ao
            on ps.account_id = ao.sf_account_id
    where ps.event_category = 'eor_quote_not_accepted_5_days'
    group by all
),

market_signals as (
    select
        2 as signal_id,
        ae.organization_id,
        cast(ae.account_id as string) as object_id,
        'account' as object_type,
        ae.latest_funding_date_enriched as event_date
    from {{ ref('int_account_enriched') }} as ae
    where ae.latest_funding_date_enriched >= current_date - 180
),

account_signals as (
    select
        3 as signal_id,
        organization_id,
        'opportunity_id' as object_id, --todo add opportunity ID
        'opportunity' as object_type,
        renewal_month as event_date
    from {{ ref('cih_organizations_overview') }}
    where renewal_month <= current_date + 90
),

lead_signals as (
    select
        4 as signal_id,
        organization_id,
        cast(profile_id as string) as object_id,
        'profile' as object_type,
        created_at::date as event_date
    from {{ ref('int_organization_profiles') }}
    where created_at >= current_date - 10
),
--source https://docs.google.com/spreadsheets/d/1JtxIQ5i3zh4GyLAjEWWopYjQGEjE92aZRGjkfCfROdo/edit?gid=962202882#gid=962202882

signal_seed as (
    select * from {{ ref('account_signals') }}
),

signal_spine as (
    select signal_id, organization_id, event_date, object_id, object_type  from product_signals
    union all
    select signal_id, organization_id, event_date, object_id, object_type from account_signals
    union all
    select signal_id, organization_id, event_date, object_id, object_type from lead_signals
    union all
    select signal_id, organization_id, event_date, object_id, object_type from market_signals

),

final as (

    select
        spine.organization_id,
        spine.event_date,
        spine.object_id,
        spine.object_type,
        seed.* exclude (signal_report_text, signal_report_url),
        coalesce(ip.name,concat(au.account_user_first_name,' ',au.account_user_last_name),'no_name') as profile_name,
        coalesce(ao.name,'no_name') as org_name,
        replace(replace(replace(seed.signal_report_text,'${contact_name}',profile_name),'${organization_name}',org_name),'${date}',spine.event_date) as signal_report_text_clean,
        {{ dbt_utils.generate_surrogate_key(['spine.organization_id','spine.signal_id','spine.object_id','spine.event_date']) }} as unique_key
    from signal_spine as spine
        left join signal_seed as seed
            on spine.signal_id = seed.signal_id
        left join account_org ao
            on spine.organization_id = cast(ao.organization_id as string)
        left join {{ ref('int_profile') }} ip
            on spine.object_id = cast(ip.profile_id as string)
        left join account_users au
            on spine.object_id = cast(au.account_user_id as string)
    where spine.organization_id is not null

)

select * from final
