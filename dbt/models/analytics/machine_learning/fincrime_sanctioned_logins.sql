-- fincrime_sanctioned_logins.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

with profiles as (
    select
        profile_uuid,
        profile_id,
        profile_type,
        citizen_country,
        first_name,
        last_name,
        street as address_street,
        city as address_city,
        zip as address_zip,
        country as address_country
    from {{ ref('dim_profile') }}
),

amplitude_sanctioned_ip_address_page_view as (
    select
        client_event_time,
        session_id,
        user_uuid as user_id,
        profile_id,
        ip_address,
        country,
        region,
        city
    from {{ ref('stg_amplitude__events') }}
    where (
        country in ('Cuba', 'Iran', 'Syria')
        or
        region in ('Zaporizhzhia', 'Donetsk', 'Kherson Oblast', 'Luhansk', 'Crimea')
    )
    and event_time > '2023-04-01'
    and event_type = 'Page View'
    and user_uuid is not null
    and profile_id is not null

),

-- user_id and profile_id were migrated to uuid's in Amplitude in Nov 23, this removes the uuid value on only keeps the id
amplitude_logins_in_restricted_regions as (
    select
        'amplitude' as source_login,
        date_trunc(month, a.client_event_time)::date as month_login,
        a.ip_address,
        a.country,
        a.region,
        coalesce(p.profile_id::string, a.profile_id) as profile_id,
        count(distinct a.session_id) as num_sessions
    from amplitude_sanctioned_ip_address_page_view as a
        left join profiles as p
            on a.profile_id = p.profile_uuid
    group by all

),

admin_logins_not_tracked_in_amplitude as (
    select
        parse_json(pe.payload):"ip"::varchar as ip_address,
        date_trunc(month, pe.created_at)::date as month_login,
        pe.profile_id,
        count(*) as num_logins
    from {{ ref('fact_profile_events') }} as pe
    where
        pe.type = 'login'
        and pe.created_at >= '2023-04-09'
        and not exists (select 1 from {{ ref('stg_amplitude__events') }} as amp where amp.ip_address = parse_json(pe.payload):"ip"::varchar)
    group by all


),

unique_ips as (
    select distinct ip_address
    from admin_logins_not_tracked_in_amplitude
),


ips_geo_location_enriched as (
    select
        unique_ips.ip_address,
        ip.country as ip_country,
        ip.region as ip_region
    from unique_ips
        left join table(ip_info_share.public.ip_location(ip_address)) as ip --noqa
),


admin_logins_with_geo_location as (
    select
        ip.ip_country,
        ip.ip_region,
        le.*
    from admin_logins_not_tracked_in_amplitude as le
        left join ips_geo_location_enriched as ip
            on le.ip_address = ip.ip_address
),

admin_logins_in_restricted_regions as (
    select
        'deel_admin' as source_login,
        ip_address,
        month_login,
        ip_country,
        ip_region,
        profile_id,
        num_logins
    from admin_logins_with_geo_location
    where (
        ip_country in ('CU', 'KP', 'SY', 'IR')
        or ip_region in ('Donetsk', 'Kherson', 'Luhansk', 'Zaporizhzhia', 'Crimea')
    )
),

amplitude_and_admin_unioned as (
    select
        source_login,
        ip_address,
        month_login,
        case
            when ip_country = 'CU' then 'Cuba'
            when ip_country = 'KP' then 'North Korea'
            when ip_country = 'SY' then 'Syria'
            when ip_country = 'IR' then 'Iran'
            when ip_country = 'UA' then 'Ukraine' else ip_country
        end as ip_country,
        ip_region,
        profile_id,
        num_logins as num_logins
    from admin_logins_in_restricted_regions

    union all


    select
        source_login,
        ip_address,
        month_login,
        country as ip_country,
        region as ip_region,
        profile_id,
        num_sessions as num_logins
    from amplitude_logins_in_restricted_regions
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['aa.source_login', 'aa.month_login', 'aa.profile_id', 'aa.ip_address']) }} as unique_key,
        aa.source_login,
        aa.ip_address,
        aa.month_login,
        aa.ip_country,
        aa.ip_region,
        aa.profile_id,
        aa.num_logins,
        p.profile_type,
        p.citizen_country,
        p.first_name,
        p.last_name,
        p.address_street,
        p.address_city,
        p.address_zip,
        p.address_country
    from amplitude_and_admin_unioned as aa
        left join profiles as p
            on aa.profile_id = p.profile_id
)

select *
from final
