{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

{%- set private_domains = "('gmail', 'letsdeel', 'yahoo', 'aol', 'googlemail', 'protonmail',
            'outlook', 'hotmail', 'mail', 'heymail', 'qq')" -%}

with contractor_advances as (
    select
        profile_id as contractor_id,
        count(*) as total_advances
    from {{ active_snapshot('advances_snapshot') }}
    where approved_at is not null
    group by 1
),

contractor_withdrawal_method as (
    select
        wms.profile_id,
        first_value(wms.payment_method) over(partition by wms.profile_id order by wms.created_at desc) as preferred_withdrawal_method,
        first_value(wms.payload['currency']) over(partition by wms.profile_id order by wms.created_at desc) as preferred_withdrawal_currency
    from {{ active_snapshot('withdraw_method_snapshot') }} as wms
    where wms.is_default = true
),

contractor_files_count as (
    select
        cf.profile_id,
        count(*) as total_contractor_uploaded_files
    from {{ active_snapshot('contractor_files_snapshot') }} as cf
    group by 1
)

select distinct
    con.profile_id as contractor_id,
    con.last_organization_id,
    cu.card_user_id,
    con.created_at,
    con.email,
    split_part(split_part(con.email, '@', 2), '.', 1) as domain,
    iff(domain in {{ private_domains }}, 'private_domain', 'professional_domain') as domain_type,
    con.name,
    con.country,
    case
        when con.company_data['phone']['number'] is not null then concat(con.company_data['phone']['code']::varchar, con.company_data['phone']['number']::varchar)
        else con.company_data['phone']::varchar
    end as phone_number,
    case
        when con.company_data['phone']['number'] is not null then try_cast(concat(regexp_replace(con.company_data['phone']['code']::varchar, '[^[:digit:]]', ''), regexp_replace(con.company_data['phone']['number']::varchar, '[^[:digit:]]', '')) as int)
        else try_cast(regexp_replace(con.company_data['phone'], '[^[:digit:]]', '') as int)
    end as phone_number_int,
    con.company_data['personal']['firstName']::varchar as first_name,
    con.company_data['personal']['lastName']::varchar as last_name,
    con.company_data['personal']['birthDate']::varchar as birth_date,
    con.company_data['personal']['country']::varchar as residential_country,
    coalesce(con.company_data['personal']['province']::varchar, con.company_data['province']::varchar, con.company_data['state']::varchar, con.company_data['personal']['state']::varchar, 'Unknown') as residential_province,
    con.company_data['personal']['city']::varchar as city,
    con.company_data['personal']['street']::varchar as street,
    con.company_data['personal']['zip']::varchar as zip,
    con.company_data['legalCompanyName']::varchar as legal_company_name,
    case
        when cu.contractor_id is not null then 1
        else 0
    end as is_deel_card_user,
    cu.created_at as got_deel_card_at,
    cadv.total_advances,
    case 
        when cadv.total_advances = 1 then 'one-time'
        when cadv.total_advances > 1 then 'repeat'
        else 'no advances'
    end as advance_user_type,
    cwm.preferred_withdrawal_method,
    cwm.preferred_withdrawal_currency::varchar as preferred_withdrawal_currency,
    cf.total_contractor_uploaded_files
from 
    {{ active_snapshot('profile_snapshot') }} as con
    left join {{ active_snapshot('card_user_snapshot') }} as cu
        on cu.contractor_id = con.profile_id
    left join contractor_advances as cadv
        on cadv.contractor_id = con.profile_id
    left join contractor_withdrawal_method as cwm
        on cwm.profile_id = con.profile_id
    left join contractor_files_count as cf
        on cf.profile_id = con.profile_id

where con.profile_type = 'contractor'
