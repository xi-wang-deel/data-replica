-- rpt_usc_contractors

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
) }}

select
    p.profile_id,
    p.company_type,
    r.company['personal']['legalStatus']::text as legal_status,
    p.country as profile_country,
    p.citizen_country,
    p.residential_country,
    p.tax_residence_country,
    p.street as address,
    p.residential_province as state,
    p.kyc,
    s.status as sanctions_screening_status,
    w.wallet_id is not null as has_alviere_wallet,
    count(distinct case when i.paid_at is not null then c.worker_profile_id end) > 0 as is_paid_l90d,
    sum(i.amount_usd) as paid_amount_usd_l90d,
    count(distinct case when le.country_code = 'US' then c.client_legal_entity_id end) as total_us_clients,
    count(distinct case when le.country_code != 'US' then c.client_legal_entity_id end) as total_non_us_clients

from {{ ref('dim_contracts') }} as c
    left join {{ ref('dim_profile') }} as p
        on c.worker_profile_id = p.profile_id
    left join {{ ref('dim_legal_entity') }} as le
        on c.client_legal_entity_id = le.legal_entity_id
    left join {{ ref('dim_child_invoices') }} as i
        on
            c.contract_id = i.contract_id
            and i.paid_at >= dateadd('day', -90, current_date)
    left join {{ ref('wallets') }} as w
        on c.worker_profile_id = w.profile_id
    left join {{ ref('dim_legal_entity') }} as ce
        on c.worker_profile_id = ce.legal_entity_id
    left join {{ ref('fact_screenings') }} as s
        on p.profile_id = s.entity_id and s.entity_type = 'Profile' and s.type = 'sanctionsIO'
    left join {{ source('deel_public', 'profile') }} as r
        on p.profile_id = r.id
where
    c.contract_type_main = 'ic'
    and c.is_active_now
    and (p.country = 'US' or p.tax_residence_country = 'US')
group by all
