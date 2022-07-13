{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["mailing"]
) }}

with base as (
    select
        p.profile_id,
        p.email,
        p.name,
        split_part(p.name, ' ', 1) as first_name,
        case
            when p.profile_type = 'client'
                then 'client'
            when p.profile_type = 'contractor'
                then 'contractor/employee'
        end as profile_type,
        p.timezone,
        tp.all_roles,
        coun.name as country,
        p.company_data['city']::varchar as city,
        coun.deel_region,
        iff(se.all_events ilike '%unsubscribe%', true, false) as unsubscribed,
        p.kyc as current_kyc,
        p.last_login as last_login_date,
        iff(p.last_login >= current_date - interval '1 month', true, false) as logged_in_last_month,
        coalesce(ca.flag, cona.flag, false) as has_active_contract,
        coalesce(c.flag, con.flag, false) as ever_had_active_contract,
        coalesce(ca_eor.flag, cona_eor.flag, false) as has_active_eor,
        coalesce(c_eor.flag, con_eor.flag, false) as ever_had_active_eor,
        coalesce(i.flag, false) as ever_paid_invoice
    from
        {{ active_snapshot('profile_snapshot') }} as p
        left join (select
                        email,
                        array_agg(distinct event_name)::text as all_events
                    from {{ ref('stg_sendgrid_events') }}
                    group by 1) se
            on p.email = se.email
        left join (select distinct
                        client_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'processing_payment')) ca
            on p.profile_id = ca.client_profile_id
                and p.profile_type = 'client'
        left join (select distinct
                        contractor_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'processing_payment')) cona
            on p.profile_id = cona.contractor_profile_id
                and p.profile_type = 'contractor'
        left join (select distinct
                        client_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'completed', 'processing_payment')) c
            on p.profile_id = c.client_profile_id
                and p.profile_type = 'client'
        left join (select distinct
                        contractor_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'completed', 'processing_payment')) con
            on p.profile_id = con.contractor_profile_id
                and p.profile_type = 'contractor'
        left join (select distinct
                        client_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'processing_payment')
                        and contract_type = 'eor') ca_eor
            on p.profile_id = ca_eor.client_profile_id
                and p.profile_type = 'client'
        left join (select distinct
                        client_profile_id,
                        true as flag
                    from {{ active_snapshot('contract_snapshot') }}
                    where status in ('in_progress', 'completed', 'processing_payment')
                    and contract_type = 'eor') c_eor
            on p.profile_id = c_eor.client_profile_id
                and p.profile_type = 'client'
        left join (select distinct
                        eor.employee_profile_id as contractor_id,
                        true as flag
                    from {{ active_snapshot('eor_contract_snapshot') }} as eor
                        inner join {{ active_snapshot('contract_snapshot') }} as c
                            on eor.contract_id = c.contract_id
                    where c.status in ('in_progress', 'completed', 'processing_payment') ) con_eor
            on p.profile_id::varchar = con_eor.contractor_id
                and p.profile_type = 'contractor'
        left join (select distinct
                        eor.employee_profile_id as contractor_id,
                        true as flag
                    from {{ active_snapshot('eor_contract_snapshot') }} as eor
                        inner join {{ active_snapshot('contract_snapshot') }} as c
                            on eor.contract_id = c.contract_id
                    where c.status in ('in_progress', 'processing_payment') ) cona_eor
            on p.profile_id::varchar = cona_eor.contractor_id
                and p.profile_type = 'contractor'
        left join (select distinct
                        client_profile_id as profile_id,
                        true as flag
                    from {{ ref('base_invoices') }}
                    where status = 'paid') i
            on p.profile_id = i.profile_id
                and p.profile_type = 'client'
        left join (select
                        profile_id,
                        array_agg(distinct role)::text as all_roles
                    from {{ active_snapshot('team_profile_snapshot') }}
                    group by 1) tp
            on p.profile_id = tp.profile_id
        left join {{ ref('dim_country') }} coun
            on p.country = coun.alpha_2
    where p.company_data is not null
    and not (p.email ilike '%qq.com%' and ever_paid_invoice = false)
),

leads as (
    select
        999999 as profile_id,
        fil.lead_email as email,
        fil.lead_name as name,
        split_part(fil.lead_name, ' ', 1) as first_name,
        'prospect' as profile_type,
        null as timezone,
        null as all_roles,
        coun.name as country,
        null as city,
        coun.deel_region,
        false as unsubscribed,
        null as current_kyc,
        null as last_login_date,
        false as logged_in_last_month,
        false as has_active_contract,
        false as ever_had_active_contract,
        false as has_active_eor,
        false as ever_had_active_eor,
        false as ever_paid_invoice
    from
        {{ ref('fact_inbound_leads') }} as fil
        left join {{ ref('dim_country') }} coun
            on fil.lead_country_code = coun.alpha_2
        left join {{ active_snapshot('profile_snapshot') }} as ps
            on fil.lead_email = ps.email
    where ps.email is null
        and fil.lead_email not ilike '%qq.com%'
),

final as (
    select *
    from base
    union
    select *
    from leads
)

select
    {{ dbt_utils.surrogate_key(['profile_id', 'email']) }} as pk,
    profile_id,
    email,
    name,
    first_name,
    profile_type,
    timezone,
    all_roles,
    country,
    city,
    deel_region,
    unsubscribed,
    current_kyc,
    last_login_date,
    logged_in_last_month,
    has_active_contract,
    ever_had_active_contract,
    has_active_eor,
    ever_had_active_eor,
    ever_paid_invoice
from final