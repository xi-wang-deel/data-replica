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

invoice_data_eor as (
    select
        p.profile_id as eor_profile_id,
        min(t.created_at) as first_paid_invoice_at
    from {{ ref('fact_contracts') }} fc
        left join {{ ref('fact_eor_contracts') }} eor on fc.contract_id = eor.contract_id
        left join {{ ref('dim_profile') }} p on eor.employee_profile_id = p.profile_id
        left join {{ ref('fact_transactions') }} t on t.contract_id = fc.contract_id
    where fc.contract_type = 'eor'
    and t.transaction_type = 'pay_out'
    and p.profile_id is not null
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
    union all
    select
        eor_profile_id as profile_id,
        'eor' as type,
        first_paid_invoice_at
    from invoice_data_eor
),

invoice_data_pivoted as (
    select
        profile_id,
        type,
        first_paid_invoice_at,
        iff(type = 'client', first_paid_invoice_at, null) as client_first_paid_invoice_at,
        iff(type = 'contractor', first_paid_invoice_at, null) as contractor_first_paid_invoice_at,
        iff(type = 'eor', first_paid_invoice_at, null) as eor_first_paid_invoice_at
    from
        invoice_data_unioned
),

invoice_data_deduped as (
    select
        profile_id,
        min(client_first_paid_invoice_at) as client_first_paid_invoice_at,
        min(contractor_first_paid_invoice_at) as contractor_first_paid_invoice_at,
        min(eor_first_paid_invoice_at) as eor_first_paid_invoice_at
    from
        invoice_data_pivoted
    group by 1
),

--adding data for the first contract for each profile
first_contracts as (
    select
       fc.client_profile_id as profile_id,
       'client' as profile_type,
       fc.effective_date,
       fc.client_signed_at,
       fc.contractor_signed_at,
       fc.created_at as contract_created_at,
       fc.updated_at,
       fc.status
    from {{ ref('fact_contracts') }} fc
    where client_profile_id > 0
    qualify row_number() over (partition by client_profile_id order by contract_created_at asc) = 1
    union all
    select
       fc.contractor_profile_id as profile_id,
       'contractor' as profile_type,
       fc.effective_date,
       fc.client_signed_at,
       fc.contractor_signed_at,
       fc.created_at as contract_created_at,
       fc.updated_at,
       fc.status
    from {{ ref('fact_contracts') }} fc
    inner join {{ ref('dim_profile') }} dp on dp.profile_id = fc.contractor_profile_id and dp.is_employee = 'false'
    where fc.contractor_profile_id > 0
    qualify row_number() over (partition by fc.contractor_profile_id order by contract_created_at asc) = 1
    union all
    select
       fc.contractor_profile_id as profile_id,
       'eor' as profile_type,
       fc.effective_date,
       fc.client_signed_at,
       fc.contractor_signed_at,
       fc.created_at as contract_created_at,
       fc.updated_at,
       fc.status
    from {{ ref('fact_contracts') }} fc
    inner join {{ ref('dim_profile') }} dp on dp.profile_id = fc.contractor_profile_id and dp.is_employee = 'true'
    where fc.contractor_profile_id > 0
    qualify row_number() over (partition by fc.contractor_profile_id order by contract_created_at asc) = 1
),

zd_tickets as (
    select
       zdt.id,
       zdt.created_at as ticket_created_at,
       dp.profile_id
    from {{ ref('zd_tickets') }} zdt
    inner join {{ ref('zd_users') }} zdu on zdu.id = zdt.requester_id
    inner join {{ ref('dim_profile') }} dp on dp.email = zdu.email
    where lower(zdt.root_cause_team) = 'onboarding'
)

select
    p.profile_id,
    p.created_at,
    case
        when p.is_employee = 'true' then 'eor'
        else p.profile_type
    end as profile_type,
    p.current_onboarding_step,
    p.current_onboarding_step_date,
    iff(p.current_onboarding_step = 'PROFILE_COMPLETED', true, false) as is_signup_completed,
    iff((case
            when p.profile_type = 'client' and p.is_employee = 'false' then idp.client_first_paid_invoice_at
            when p.profile_type = 'contractor' and p.is_employee = 'false' then idp.contractor_first_paid_invoice_at
            when p.profile_type = 'contractor' and p.is_employee = 'true' then idp.eor_first_paid_invoice_at
        end) is not null, true, false) as is_activation_completed,
    case
        when p.profile_type = 'client' and p.is_employee = 'false' then idp.client_first_paid_invoice_at
        when p.profile_type = 'contractor' and p.is_employee = 'false' then idp.contractor_first_paid_invoice_at
        when p.profile_type = 'contractor' and p.is_employee = 'true' then idp.eor_first_paid_invoice_at
    end as first_received_payment_at,
    iff(zt.ticket_created_at >= p.created_at and zt.ticket_created_at <= first_received_payment_at, true, false) as zd_ticket_in_30day_activation,
    fc.effective_date::timestamp_ntz as first_contract_effective_date,
    fc.client_signed_at as first_contract_client_signed_at,
    fc.contractor_signed_at as first_contract_contractor_signed_at,
    fc.contract_created_at as first_contract_created_at,
    fc.updated_at as first_contract_updated_at,
    fc.status as first_contract_status,
    datediff(minute,p.created_at,first_contract_contractor_signed_at) as minutes_from_sign_up_start_to_contractor_signed,
    case
        when is_signup_completed = 'true' then datediff(minute,p.current_onboarding_step_date,first_contract_contractor_signed_at)
    end as minutes_from_sign_up_end_to_contractor_signed,
    datediff(minute,p.created_at,first_received_payment_at) as minutes_from_sign_up_start_to_first_invoice,
    case
        when is_signup_completed = 'true' then datediff(minute,p.current_onboarding_step_date,first_received_payment_at)
    end as minutes_from_sign_up_end_to_first_invoice,
    fcr.review_id as onboarding_csat_review_id
from
    {{ active_snapshot('profile_snapshot') }} p
    left join invoice_data_deduped idp
        on p.profile_id = idp.profile_id
    left join first_contracts fc
        on fc.profile_id = p.profile_id
    left join zd_tickets zt
        on zt.profile_id = p.profile_id
    left join {{ ref('fact_csat_ratings') }} fcr
        on fcr.profile_id = p.profile_id and fcr.product = 'onboarding' and p.profile_type = 'contractor' and p.is_employee = 'false'
where
    p.current_onboarding_step is not null
    and date_trunc('day', p.created_at) > '2022-04-20'
    and p.profile_type in ('client', 'contractor')
qualify row_number() over (partition by p.profile_id order by p.created_at) = 1