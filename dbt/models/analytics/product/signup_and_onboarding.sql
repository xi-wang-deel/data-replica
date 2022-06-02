{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with invoice_data_client as (
    select
        client_profile_id,
        min(paid_at) as first_paid_invoice_at
    from {{ ref('fact_invoices') }}
    where
        status = 'paid'
        and paid_at is not null
    group by 1
),

invoice_data_contractor as (
    select
        fw.withdrawer_profile_id as contractor_profile_id,
        min(fw.paid_at)::timestamp_ntz as first_paid_invoice_at
    from {{ ref('dim_profile') }} dp
    inner join {{ ref('fact_withdrawal') }} fw -- only the contractors with withdrawals
        on fw.withdrawer_profile_id = dp.profile_id
            and dp.profile_type = 'contractor'
    where fw.status = 'paid'
    group by 1
),

invoice_data_unioned as (
    select
        client_profile_id as profile_id,
        'client' as type,
        first_paid_invoice_at
    from invoice_data_client
    union all
    select
        contractor_profile_id as profile_id,
        'contractor' as type,
        first_paid_invoice_at
    from invoice_data_contractor
),

invoice_data_pivoted as (
    select
        profile_id,
        type,
        first_paid_invoice_at,
        iff(type = 'client', first_paid_invoice_at, null) as client_first_paid_invoice_at,
        iff(type = 'contractor', first_paid_invoice_at, null) as contractor_first_paid_invoice_at
    from
        invoice_data_unioned
),

invoice_data_deduped as (
    select
        profile_id,
        min(client_first_paid_invoice_at) as client_first_paid_invoice_at,
        min(contractor_first_paid_invoice_at) as contractor_first_paid_invoice_at
    from
        invoice_data_pivoted
    group by 1
)

select
    p.profile_id,
    p.created_at,
    p.profile_type,
    p.current_onboarding_step,
    p.current_onboarding_step_date,
    iff(p.current_onboarding_step = 'PROFILE_COMPLETED', true, false) as is_signup_completed,
    iff(iff(p.profile_type = 'client', idp.client_first_paid_invoice_at, idp.contractor_first_paid_invoice_at) is not null, true, false) as is_activation_completed,
    iff(p.profile_type = 'client', idp.client_first_paid_invoice_at, idp.contractor_first_paid_invoice_at)  as first_received_payment_at
from
    {{ active_snapshot('profile_snapshot') }} p
    left join invoice_data_deduped idp
        on p.profile_id = idp.profile_id
where
    p.current_onboarding_step is not null
    and date_trunc('day', p.created_at) > '2022-04-20'
    and p.profile_type in ('client', 'contractor')