-- atidiv_contractor_emails_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with ids as (
    select
        hp.hris_profile_id,
        hp.hris_profile_oid as hris_profile_public_id,
        c.contract_oid,
        p.profile_id,
        p.profile_uuid as contractor_public_id,
        hp.email
    from {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public_stream__profile') }} as p
            on p.user_id = hp.user_id
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on c.contract_id = hps.primary_contract_id
    where
        hp.organization_id = '226786'
        and hp.email not in ('marietta.davis+1@deel.wtf', 'nick@deel.com', 'samiksha@atidiv.com', 'faisal.khan@atidiv.com', 'ayushi@guildcap.com')
    qualify row_number() over (partition by hp.hris_profile_id order by p.profile_id desc nulls last) = 1
),

final as (
    select
        fe.email_id,
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        ids.contract_oid,
        fe.email_address,
        fe.email_template_name,
        fe.email_subject,
        fe.email_domain,
        fe.email_sent_at,
        fe.email_delivered_at,
        fe.email_opened_at,
        fe.email_clicked_at,
        fe.email_bounced_at

    from {{ ref('fact_emails') }} as fe
        inner join ids
            on fe.email_address = ids.email
    where fe.is_test_email = false
)

select *
from final
order by email_id asc
