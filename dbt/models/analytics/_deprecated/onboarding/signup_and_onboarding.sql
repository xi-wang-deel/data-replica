-- signup_and_onboarding.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"],
    enabled = false
) }}

with child_invoices_and_payment_statements as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_credit_notes'),
        ref('int_payment_statements'),
        ref('int_refund_statements')
    ]) }}
),

invoice_data_client as (
    select
        profile_id as client_profile_id,
        min(paid_at) as first_paid_invoice_at
    from child_invoices_and_payment_statements
    where
        is_paid = true
    group by 1
),

dim_signup_and_onboarding_steps as (
    select {{ dbt_utils.star(ref('dim_signup_and_onboarding_steps')) }}
    from {{ ref('dim_signup_and_onboarding_steps') }}
),

invoice_data_contractor as (
    -- old logic - using withdrawals
    --     select
    --         fw.withdrawer_profile_id as contractor_profile_id,
    --         min(fw.paid_at)::timestamp_ntz as first_paid_invoice_at
    --     from {{ ref('dim_profile') }} dp
    --     inner join {{ ref('fact_withdrawals') }} fw -- only the contractors with withdrawals
    --         on fw.withdrawer_profile_id = dp.profile_id
    --             and dp.profile_type = 'contractor'
    --     where fw.status = 'paid'
    --     group by 1

    -- new logic - using pay-ins from Deel to the contractors account at Deel.
    select
        dp.profile_id as contractor_profile_id,
        min(ft.created_at)::timestamp_ntz as first_paid_invoice_at
    from {{ ref('dim_profile') }} as dp
        left join {{ ref('fact_transactions') }} as ft on dp.profile_id = ft.profile_id
    where
        dp.profile_type = 'contractor'
        and ft.transaction_type = 'pay_in'
    group by 1
),

invoice_data_eor as (
    select
        p.profile_id as eor_profile_id,
        min(t.created_at) as first_paid_invoice_at
    from {{ ref('int_contracts') }} as fc
        left join {{ ref('int_eor_contracts') }} as eor on fc.contract_id = eor.contract_id
        left join {{ ref('dim_profile') }} as p on eor.worker_profile_id = p.profile_id
        left join {{ ref('fact_transactions') }} as t on fc.contract_id = t.contract_id
    where
        fc.contract_type = 'eor'
        and t.transaction_type = 'pay_out'
        and p.profile_id is not null
    group by 1
),

invoice_data_hris as (
    select
        dp.profile_id as hris_profile_id,
        min(ft.created_at)::timestamp_ntz as first_paid_invoice_at
    from {{ ref('dim_profile') }} as dp
        left join {{ ref('fact_transactions') }} as ft on dp.profile_id = ft.profile_id
    where dp.profile_type = 'hris_direct_employee'
    group by 1
),

invoice_data_gp as (
    select
        dp.profile_id as gp_profile_id,
        min(ft.created_at)::timestamp_ntz as first_paid_invoice_at
    from {{ ref('dim_profile') }} as dp
        left join {{ ref('fact_transactions') }} as ft on dp.profile_id = ft.profile_id
    where dp.profile_type = 'direct_employee'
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
    union all
    select
        hris_profile_id as profile_id,
        'hris' as type,
        first_paid_invoice_at
    from invoice_data_hris
    union all
    select
        gp_profile_id as profile_id,
        'global_payroll' as type,
        first_paid_invoice_at
    from invoice_data_gp
),

invoice_data_pivoted as (
    select
        profile_id,
        type,
        first_paid_invoice_at,
        iff(type = 'client', first_paid_invoice_at, null) as client_first_paid_invoice_at,
        iff(type = 'contractor', first_paid_invoice_at, null) as contractor_first_paid_invoice_at,
        iff(type = 'eor', first_paid_invoice_at, null) as eor_first_paid_invoice_at,
        iff(type = 'gp', first_paid_invoice_at, null) as gp_first_paid_invoice_at,
        iff(type = 'hris', first_paid_invoice_at, null) as hris_first_paid_invoice_at
    from
        invoice_data_unioned
),

invoice_data_deduped as (
    select
        profile_id,
        min(client_first_paid_invoice_at) as client_first_paid_invoice_at,
        min(contractor_first_paid_invoice_at) as contractor_first_paid_invoice_at,
        min(eor_first_paid_invoice_at) as eor_first_paid_invoice_at,
        min(gp_first_paid_invoice_at) as gp_first_paid_invoice_at,
        min(hris_first_paid_invoice_at) as hris_first_paid_invoice_at
    from
        invoice_data_pivoted
    group by 1
),

client_contracts as (
    select
        fc.client_profile_id as profile_id,
        'client' as profile_type,
        fc.effective_date,
        fc.client_signed_at,
        fc.worker_signed_at as contractor_signed_at,
        fc.created_at as contract_created_at,
        fc.updated_at,
        fc.status
    from {{ ref('int_contracts') }} as fc
    where fc.client_profile_id > 0
    qualify row_number() over (partition by fc.client_profile_id order by fc.created_at asc) = 1
),

contractor_contracts as (
    select
        fc.contractor_profile_id as profile_id,
        'contractor' as profile_type,
        fc.effective_date,
        fc.client_signed_at,
        fc.contractor_signed_at,
        fc.created_at as contract_created_at,
        fc.updated_at,
        fc.status
    from {{ ref('stg_deel_public__contract') }} as fc
        inner join {{ ref('dim_profile') }} as dp on fc.contractor_profile_id = dp.profile_id and dp.is_employee = 'false'
    where fc.contractor_profile_id > 0
    qualify row_number() over (partition by fc.contractor_profile_id order by fc.created_at asc) = 1
),

eor_contracts as (
    select
        fc.contractor_profile_id as profile_id,
        'eor' as profile_type,
        fc.effective_date,
        fc.client_signed_at,
        fc.contractor_signed_at,
        fc.created_at as contract_created_at,
        fc.updated_at,
        fc.status
    from {{ ref('stg_deel_public__contract') }} as fc
        inner join {{ ref('dim_profile') }} as dp on fc.contractor_profile_id = dp.profile_id and dp.is_employee = 'true'
    where fc.contractor_profile_id > 0
    qualify row_number() over (partition by fc.contractor_profile_id order by fc.created_at asc) = 1
),


first_contracts as (
    select * from client_contracts
    union all
    select * from contractor_contracts
    union all
    select * from eor_contracts
),

zd_tickets as (
    select
        dp.profile_id,
        min(zdt.created_at) as ticket_created_at
    from {{ ref('zendesk_support_deel__tickets') }} as zdt
        inner join {{ ref('int_zendesk_support_deel__users') }} as zdu on zdt.requester_id = zdu.user_id
        inner join {{ ref('dim_profile') }} as dp on zdu.email = dp.email
    where lower(zdt.zd_rc_0_product_vertical) = 'onboarding'
    group by 1
),

-- changing the logic for current_onboarding_step and current_onboarding_step_date as after introducing the onboarding steps,
-- the signup steps got overwritten and PROFILE_COMPLETED steps is no longer the final step
change_current_onboarding_step as (
    select
        sao.profile_id,
        case when dsao.current_step = 'PROFILE_COMPLETED' then dsao.current_step else sao.current_onboarding_step end as current_onboarding_step,
        case when dsao.current_step = 'PROFILE_COMPLETED' then dsao.current_step_completed_datetime else sao.current_onboarding_step_date end
            as current_onboarding_step_date
    from {{ ref('stg_deel_public__profile') }} as sao
        left join dim_signup_and_onboarding_steps as dsao
            on
                sao.profile_id = dsao.profile_id
                and dsao.current_step = 'PROFILE_COMPLETED'
),

signup_and_onboarding_completed_at as (
    select
        profile_id,
        max(case when current_step = 'PROFILE_COMPLETED' then current_step_completed_datetime end) as signup_completed_datetime,
        max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_datetime end) as onboarding_completed_datetime,
        max(case when current_step = 'UPLOAD_COMPLIANCE_DOCUMENTS' then current_step_completed_datetime end)
            as compliance_documents_completed_datetime
    -- datediff(minute, signup_completed_datetime, onboarding_completed_datetime) as minutes_in_onboarding
    from dim_signup_and_onboarding_steps
    group by 1
),

minutes_signup_and_onboarding_completed_at as (
    select distinct
        profile_id,
        total_time_spent_on_all_steps / 60 as minutes_in_onboarding
    from dim_signup_and_onboarding_steps
),

completed_signup_but_no_onboarding_started as (
    select
        profile_id,
        count(case when current_step = 'PROFILE_COMPLETED' then current_step end) as signup_completed,
        count(case when signup_or_onboarding_step = 'onboarding_step' then current_step end) as onboarding_steps,
        true as completed_signup_no_onboarding_started
    from dim_signup_and_onboarding_steps
    group by 1
    having onboarding_steps = 0 and signup_completed = 1
),

remove_profiles_with_deel_emails as (
    select distinct dp.profile_id
    from {{ ref('dim_profile') }} as dp
        left join {{ ref('dim_user') }} as du on dp.user_id = du.user_id
    where (du.email like '%deel.com%' or du.email like '%deel.wtf%')
),

final as (
    select
        p.profile_id,
        p.created_at,
        case
            when p.is_employee = 'true' then 'eor'
            when p.profile_type = 'hris_direct_employee' then 'hris'
            when p.profile_type = 'direct_employee' then 'global_payroll'
            else p.profile_type
        end as profile_type,
        cos.current_onboarding_step,
        cos.current_onboarding_step_date,
        soc.signup_completed_datetime,
        soc.onboarding_completed_datetime,
        soc.compliance_documents_completed_datetime,
        msoc.minutes_in_onboarding,
        iff(cos.current_onboarding_step = 'PROFILE_COMPLETED', true, false) as is_signup_completed,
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
        datediff(minute, p.created_at, first_contract_contractor_signed_at) as minutes_from_sign_up_start_to_contractor_signed,
        case
            when is_signup_completed = 'true' then datediff(minute, cos.current_onboarding_step_date, first_contract_contractor_signed_at)
        end as minutes_from_sign_up_end_to_contractor_signed,
        datediff(minute, p.created_at, first_received_payment_at) as minutes_from_sign_up_start_to_first_invoice,
        case
            when is_signup_completed = 'true' then datediff(minute, cos.current_onboarding_step_date, first_received_payment_at)
        end as minutes_from_sign_up_end_to_first_invoice,
        fcr.review_id as onboarding_csat_review_id,
        case when datediff(minute, first_received_payment_at, soc.onboarding_completed_datetime) <= 43200 then 'yes' end
            as activated_30days_after_onboarding,
        case when datediff(minute, first_received_payment_at, soc.onboarding_completed_datetime) <= 86400 then 'yes' end
            as activated_60days_after_onboarding,
        nos.completed_signup_no_onboarding_started
    from
        {{ ref('stg_deel_public__profile') }} as p
        left join invoice_data_deduped as idp
            on p.profile_id = idp.profile_id
        left join change_current_onboarding_step as cos
            on p.profile_id = cos.profile_id
        left join signup_and_onboarding_completed_at as soc
            on p.profile_id = soc.profile_id
        left join minutes_signup_and_onboarding_completed_at as msoc
            on p.profile_id = msoc.profile_id
        left join first_contracts as fc
            on p.profile_id = fc.profile_id
        left join zd_tickets as zt
            on p.profile_id = zt.profile_id
        left join {{ ref('fact_csat_ratings') }} as fcr
            on p.profile_id = fcr.profile_id and fcr.product = 'onboarding' and p.profile_type = 'contractor' and p.is_employee = 'false'
        left join completed_signup_but_no_onboarding_started as nos
            on p.profile_id = nos.profile_id
        left join remove_profiles_with_deel_emails as rde
            on p.profile_id = rde.profile_id
    where
        p.current_onboarding_step is not null
        and date_trunc('day', p.created_at) > '2022-04-20'
        and p.profile_type in ('client', 'contractor', 'hris_direct_employee', 'direct_employee')
        and rde.profile_id is null  --removing all profiles with deel emails (Deel employees/contractors and test accounts)
    qualify row_number() over (partition by p.profile_id order by p.created_at, onboarding_csat_review_id) = 1
)

select * from final
