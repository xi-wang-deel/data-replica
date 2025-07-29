-- int_profile

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'core']
) }}

-- CLIENTS

with invoices as (
    select
        profile_id,
        invoice_id,
        status,
        contractor_profile_id,
        type,
        organization_id,
        paid_at,
        payment_processed_at,
        is_paid
    from {{ ref('int_child_invoices') }}
    union all
    select
        profile_id,
        invoice_id,
        status,
        contractor_profile_id,
        type,
        organization_id,
        paid_at,
        payment_processed_at,
        is_paid
    from {{ ref('int_refund_statements') }}
    union all
    select
        profile_id,
        invoice_id,
        status,
        contractor_profile_id,
        type,
        organization_id,
        paid_at,
        payment_processed_at,
        is_paid
    from {{ ref('int_credit_notes') }}
    union all
    select
        profile_id,
        invoice_id,
        status,
        contractor_profile_id,
        type,
        organization_id,
        paid_at,
        payment_processed_at,
        is_paid
    from {{ ref('int_payment_statements') }}
),

deduping_team_profile as (
    select
        tps.profile_id,
        tps.team_id,
        tps.role,
        bt.owner_id
    from
        {{ ref('stg_deel_public__team_profiles') }} as tps
        left join {{ ref('base_team') }} as bt
            on tps.team_id = bt.team_id
    qualify row_number() over (partition by tps.profile_id order by tps._fivetran_synced asc, tps.team_id asc) = 1
),

deduping_organization_profile as (
    select
        ops.profile_id,
        ops.organization_id,
        ops.role,
        org.creator_profile_id,
        pa.is_deel_hr_enabled,
        pa.is_global_payroll_enabled
    from
        {{ ref('stg_deel_public__organization_profiles') }} as ops
        left join {{ ref('stg_deel_public__organizations') }} as org
            on ops.organization_id = org.organization_id
        left join {{ ref('int_product_activations') }} as pa
            on org.organization_id = pa.organization_id
    qualify row_number() over (partition by ops.profile_id order by ops._fivetran_synced asc, org.creator_profile_id asc) = 1
),

last_client_org as (
    select distinct
        tps.profile_id,
        first_value(bt.organization_id) over (partition by tps.profile_id order by bt.created_at desc) as last_organization_id
    from {{ ref('stg_deel_public__team_profiles') }} as tps
        inner join {{ ref('base_team') }} as bt
            on tps.team_id = bt.team_id
),

last_org_per_profile_invoice as (
    select distinct
        iff(inv.contractor_profile_id > 0, inv.contractor_profile_id, inv.profile_id) as profile_id_new,
        first_value(inv.organization_id) over (partition by profile_id_new order by inv.paid_at desc, invoice_id desc) as last_organization_id
    from invoices as inv
    where
        inv.is_paid = true
),

opportunity_domains as (
    select distinct split_part(split_part(o.email, '@', 2), '.', 1) as opp_domain
    from
        {{ ref('stg_salesforce_deel__contacts') }} as o
        inner join {{ ref('stg_salesforce_deel__opportunity_contact_roles') }} as c
            on o.contact_id = c.contact_id
),

first_profile_with_domain as (
    select
        domain,
        profile_id,
        created_at
    from {{ ref('stg_deel_public__profile') }}
    qualify row_number() over (partition by domain order by created_at asc) = 1
),

clean_sf_contact_info as (
    select distinct
        email as contact_email,
        first_value(contact_id) over (partition by email order by contact_created_at desc, contact_id asc) as last_sf_contact_id
    from {{ ref('stg_salesforce_deel__contacts') }}
    where
        email is not null
        and contact_id is not null
),

last_paid_invoice as (
    select
        profile_id,
        max(paid_at) as last_paid_invoice
    from invoices
    where
        type = 'PAYMENT'
        and is_paid = true
    group by 1
),

churn_input as (
    select
        fr.profile_id,
        max(fr.revenue_date) as last_saas_revenue_date
    from
        {{ ref('fact_revenues_base') }} as fr
        inner join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where
        rs.is_saas = true
        and fr.contract_id is not null
    group by 1
),

client_first_inv as (
    select
        profile_id,
        min(payment_processed_at) as first_client_invoice_at
    from invoices
    group by 1
),

client_email_active as (
    select
        dp.profile_id,
        dp.last_login as last_email_login_at
    from {{ ref('stg_deel_public__profile') }} as dp
        inner join {{ ref('stg_deel_public__users') }} as du
            on dp.user_id = du.user_id
),

-- CONTRACTORS

contractor_advances as (
    select
        profile_id,
        count(*) as total_advances
    from {{ ref('stg_deel_public__advances') }}
    where approved_at is not null
    group by 1
),

contractor_withdrawal_method as (
    select
        pm.client_ref as profile_id,
        -- these window functions will get as a preferred method/currency the one with the biggest funds distribution
        -- in case there are several methods with the same distribution, we will look at creation date and finally
        -- payment method id, as the unique key of the model. This will ensure consistent output
        first_value(pm.payment_method)
            over (partition by pm.client_ref order by pm.funds_distribution desc, pm.created_at desc, pm.payment_method_id desc)
            as preferred_withdrawal_method,
        first_value(pm.currency)
            over (partition by pm.client_ref order by pm.funds_distribution desc, pm.created_at desc, pm.payment_method_id desc)
            as preferred_withdrawal_currency
    from {{ ref('stg_deel_payments__method') }} as pm
    where
        pm.archived_at is null
        and pm.status = 'APPROVED'
        -- new model has alphanumeric values, so we exclude them as they won't join and will throw an error
        and regexp_like(pm.client_ref, '^[0-9]+$')
),

contractor_files_count as (
    select
        cf.profile_id,
        count(*) as total_contractor_uploaded_files
    from {{ ref('stg_deel_public__contractor_files') }} as cf
    group by 1
),

firstbase_leads as (
    select
        sf.lead_id,
        sf.email as lead_email,
        sf.partner_lead_source as partner_ref_code
    from {{ ref('stg_salesforce_deel__leads') }} as sf
    where
        sf.partner_lead_source = 'firstbaseapi'
        and sf.email not like '%deel%'
),

users_with_employee_and_contractor_profiles as (
    select
        user_id,
        profile_id,
        is_employee
    from {{ ref('stg_deel_public__profile') }}
    where
        profile_type = 'contractor'
        and is_employee in (false, true)  -- don't need this line if there's no nulls
        and archived_at is null
    qualify count(distinct is_employee) over (partition by user_id) > 1
    order by 1, 2
),

employee_profiles_with_both_profiles as (
    select distinct
        profile_id,
        true as employee_has_contractor_profile
    from users_with_employee_and_contractor_profiles
    where is_employee = true
),

dispute_duration_1 as (
    select
        profileid,
        type,
        createdat
    from
        {{ source('deel_public', 'profileevents') }}
    where
        type in ('kyc.cdd1.approved', 'disputes.dispute_raised')
    qualify
        createdat <= max(case when type = 'kyc.cdd1.approved' then createdat end) over (partition by profileid)
        and count(case when type = 'disputes.dispute_raised' then 1 end) over (partition by profileid) >= 1
    order by 1 desc
),

dispute_duration_2 as (
    select
        profileid,
        max(case when type = 'kyc.cdd1.approved' then createdat end) as cdd1_approval_date,
        max(case when type = 'disputes.dispute_raised' then createdat end) as dispute_raised_date,
        datediff(hours, dispute_raised_date, cdd1_approval_date) / 24 as days_from_dispute_to_cdd1_approval
    from dispute_duration_1
    group by 1
    having dispute_raised_date is not null
),

blocked_contractors as (
    select
        entity_id as profile_id,
        created_at as profile_blocked_at
    from {{ ref('stg_deel_public__screenings') }}
    where
        true
        and status = 'blocked'
        and type = 'userBlock'
        and entity_type = 'Profile'
),

deel_community as (
    select distinct profile_id from {{ ref('stg_deel_community__community_bulk_data') }}
),

eligible_for_advance as (
    select distinct
        ei.contractor_id,
        ei.validity_start_at::date as validity_start_date,
        ei.validity_end_at::date as validity_end_date
    from {{ ref('stg_deel_public__advance_eligibility_intervals') }} as ei
    where ei.validity_end_at is null
),

user_deel_card_metrics as (
    select
        card_user_id,
        boolor_agg(is_active) as has_active_card,
        sum(num_approved_transactions) as num_approved_transactions
    from {{ ref('int_deel_card_cards') }}
    group by 1
),

deel_cards_users as (
    select
        cu.card_user_id,
        cu.created_at,
        cu.contractor_id,
        udcm.has_active_card,
        udcm.num_approved_transactions
    from
        {{ ref('stg_deel_cards__users') }} as cu
        left join user_deel_card_metrics as udcm
            on cu.card_user_id = udcm.card_user_id
    qualify row_number() over (partition by cu.contractor_id order by cu.created_at desc) = 1
),

email_onboarded as (
    select
        profile_id,
        max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_at end) as email_onboarded_at
    from {{ ref('int_signup_and_onboarding') }}
    where
        current_step_completed_at is not null
        and profile_type in ('client', 'contractor')
    group by 1
),

onboarding_status as (
    select
        profile_id,
        current_step as onboarding_status
    from {{ ref('int_signup_and_onboarding_pivoted') }}
),

tags as (

    select
        profile_id,
        array_agg(tag_name) within group (order by tag_name) as profile_current_admin_tags
    from {{ ref('product_admin_tags') }}
    where profile_id is not null
    group by 1
),

personal_info as (

    select
        employee_id,
        max(dob) as birth_date
    from {{ ref('stg_sensitive_internal__contract_personal_information') }}
    group by 1

),

internal_employees as (
    select c.worker_profile_id as profile_id
    from {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__hris_employments') }} as he
            on hp.hris_profile_id = he.hris_profile_id
        left join {{ ref('int_contracts') }} as c
            on he.contract_oid = c.contract_oid
    where
        hp.organization_id = 3536
        and c.is_active_now = true
        and c.worker_profile_id is not null
),

demo_profiles as (
    select demo.demo_profile_id
    from {{ ref('stg_deel_demo__profile') }} as demo
    group by 1
),

-- csv mass uploads for ic contractor work submissions (hourly report)
mass_uploads as (
    select
        ej.creator_id as profile_id,
        count(distinct ej.etl_job_id) as count_ic_mass_work_uploads,
        count(distinct case when edr.errors is not null then edr.job_id end) as count_ic_mass_work_uploads_with_errors
    from {{ ref('stg_deel_public__etl_jobs') }} as ej
        inner join {{ ref('stg_deel_public__etl_data_rows') }} as edr
            on ej.etl_job_id = edr.job_id
    where ej.preset in ('payg_work_reports', 'milestone_reports', 'adjustment_reports')
    group by 1
),

earned_wage_access_workers as (
    select
        profile_id,
        status
    from {{ ref('stg_deel_earned_wage_access__workers') }}
    qualify row_number() over (partition by profile_id order by iff(status = 'ACTIVE', 1, 0) desc) = 1
),

organization_main_pocs as (
    select
        -- IDs
        profile_id,
        -- Strings
        poc_type,
        poc_notes,
        poc_level,
        lower(array_to_string(products, ', ')) as poc_products_list
    from
        {{ ref('stg_deel_public__organization_main_pocs') }}
    qualify (row_number() over (partition by profile_id order by created_at desc)) = 1
),

deel_expense_cards as (
    select
        profile_id,
        iff(status = 'ACTIVE', true, false) as is_expense_card_enabled
    from {{ ref('stg_deel_expense_cards__employees') }}
),

last_contractor_paid_invoice as (
    select
        contractor_profile_id,
        max(paid_at) as last_contractor_invoice_paid_at
    from invoices
    where status = 'paid'
    group by all
),

final as (
    select distinct
        bp.profile_id,
        bp.profile_uuid,
        bp.user_id,
        bp.team_id,
        bp.current_legal_entity_id,
        bp.profile_type,
        bp.profile_category,
        bp.is_employee,
        bp.created_at,
        bp.email,
        bp.domain,
        bp.domain_type,
        bp.name,
        bp.country as country,
        bp.kyc,
        coalesce(demo_profiles.demo_profile_id is not null, false) as is_demo_profile,
        bp.job_title,
        bp.is_compliance_review_confirmed,
        bp.first_time_invoice_review_status,
        bp.has_accepted_get_hired_program,
        case
            when bp.profile_id = 270222 then 9644 -- ciklum -- TODO to be removed after shield release + comp. strucutre review https://letsdeel.atlassian.net/browse/DR-1864
            when bp.profile_id = 100996 then 3884 -- bitpanda
            when bp.profile_id = 146894 then 33070 -- atelusinternational
            else coalesce(bp.last_organization_id, lco.last_organization_id, lop.last_organization_id)
        end as last_organization_id,
        bp.timezone,
        bp.first_name,
        bp.middle_name,
        bp.last_name,
        {{ english_characters_only('bp.first_name') }} as first_name_english_characters,
        {{ english_characters_only('bp.last_name') }} as last_name_english_characters,
        bp.username,
        coalesce(bp.birth_date, pi.birth_date) as birth_date,
        bp.age,
        bp.age_bracket,
        bp.age_bracket_year,
        bp.citizen_country,
        bp.residential_country,
        bp.tax_residence_country,
        bp.invoicing_country,
        bp.residential_province,
        bp.city,
        bp.street,
        bp.zip,
        bp.phone_number,
        bp.legal_company_name,
        bp.company_country,
        bp.company_province,
        bp.company_city,
        bp.company_zip,
        bp.company_street,
        bp.company_timezone,
        bp.company_type,
        bp.company_tax_id,
        bp.company_personal_citizen,
        bp.company_personal_id_type,
        bp.company_personal_id,
        bp.is_auto_withdraw_enabled,
        dec.is_expense_card_enabled,
        coalesce(int_emp.profile_id is not null, false) as is_deel_employee,
        ewa.status as earned_wage_access_status,
        pocs.poc_type,
        pocs.poc_notes,
        pocs.poc_level,
        pocs.poc_products_list,

        -- Clients
        ci.last_saas_revenue_date,
        case
            when ci.last_saas_revenue_date is null then null
            when
                date_trunc('month', ci.last_saas_revenue_date)
                < date_trunc('month', current_timestamp() - interval '2 months') then true
            else false
        end as is_churn,
        lpi.last_paid_invoice,
        csci.last_sf_contact_id,
        case
            when dtp.owner_id is null then 'no_team'
            when dtp.owner_id = bp.profile_id then 'team_owner'
            else 'team_member'
        end as team_status,
        case
            when dop.creator_profile_id is null then 'no_org'
            when dop.creator_profile_id = bp.profile_id then 'org_owner'
            else 'org_member'
        end as org_status,
        dtp.role as team_role_latest,
        dop.role as org_role_latest,
        bp.last_login,
        iff(od.opp_domain is null, false, true) as is_opportunity_with_that_domain,
        fpwd.profile_id as pid_test,
        iff(fpwd.profile_id is not null, true, false) as is_first_profile_with_domain,
        iff(
            bp.domain_type = 'professional_domain'
            and team_status in ('no_team', 'team_owner')
            and org_status in ('no_org', 'org_owner')
            and is_opportunity_with_that_domain = false
            and is_first_profile_with_domain = true, true, false
        ) as is_self_signup,
        dd2.days_from_dispute_to_cdd1_approval,
        mass_uploads.count_ic_mass_work_uploads,
        mass_uploads.count_ic_mass_work_uploads_with_errors,
        dd2.cdd1_approval_date,
        fci.first_client_invoice_at,
        cea.last_email_login_at,
        eo.email_onboarded_at, -- for clients and contractors
        os.onboarding_status,

        -- Contractors
        cu.card_user_id,
        cu.contractor_id is not null as is_deel_card_user,
        cu.created_at as got_deel_card_at,
        cu.card_user_id is not null and cu.has_active_card as has_active_deel_card,
        cu.card_user_id is not null and cu.has_active_card and cu.num_approved_transactions > 0 as is_active_deel_card_user,
        cadv.total_advances,
        case
            when cadv.total_advances = 1 then 'one-time'
            when cadv.total_advances > 1 then 'repeat'
            else 'no advances'
        end as advance_user_type,
        cwm.preferred_withdrawal_method,
        cwm.preferred_withdrawal_currency::varchar as preferred_withdrawal_currency,
        cf.total_contractor_uploaded_files,
        case
            when fri.invitee_profile_id is not null then 'referral'
            when fl.lead_email is not null then 'firstbase'
        end as user_source_type,
        (bc.profile_id is not null) as is_contractor_blocked,
        pp.last_contractor_invoice_paid_at,
        bc.profile_blocked_at,
        bp.archived_at,
        ebp.employee_has_contractor_profile,
        dc.profile_id is not null as is_deel_community_user,
        dop.is_deel_hr_enabled,
        dop.is_global_payroll_enabled,
        ea.contractor_id is not null as is_eligible_for_advance,
        tg.profile_current_admin_tags
    from
        {{ ref('stg_deel_public__profile') }} as bp
        -- Clients
        left join deduping_team_profile as dtp
            on bp.profile_id = dtp.profile_id
        left join deduping_organization_profile as dop
            on bp.profile_id = dop.profile_id
        left join opportunity_domains as od
            on split_part(split_part(bp.email, '@', 2), '.', 1) = od.opp_domain
        left join first_profile_with_domain as fpwd
            on bp.profile_id = fpwd.profile_id
        left join last_client_org as lco
            on bp.profile_id = lco.profile_id
        left join last_org_per_profile_invoice as lop
            on bp.profile_id = lop.profile_id_new
        left join clean_sf_contact_info as csci
            on bp.email = csci.contact_email
        left join last_paid_invoice as lpi
            on bp.profile_id = lpi.profile_id
        left join churn_input as ci
            on bp.profile_id = ci.profile_id
        left join {{ ref('stg_deel_public__referral_invitations') }} as fri
            on bp.profile_id = fri.invitee_profile_id
        left join firstbase_leads as fl
            on bp.email = fl.lead_email
        left join dispute_duration_2 as dd2
            on bp.profile_id = dd2.profileid
        -- Contractors
        left join deel_cards_users as cu
            on bp.profile_id = cu.contractor_id
        left join contractor_advances as cadv
            on bp.profile_id = cadv.profile_id
        left join contractor_withdrawal_method as cwm
            on bp.profile_id = cwm.profile_id
        left join contractor_files_count as cf
            on bp.profile_id = cf.profile_id
        left join employee_profiles_with_both_profiles as ebp
            on bp.profile_id = ebp.profile_id
        left join blocked_contractors as bc
            on bp.profile_id = bc.profile_id
        left join deel_community as dc
            on bp.profile_id = dc.profile_id
        left join eligible_for_advance as ea
            on bp.profile_id = ea.contractor_id
        left join client_first_inv as fci
            on bp.profile_id = fci.profile_id
        left join client_email_active as cea
            on bp.profile_id = cea.profile_id
        left join email_onboarded as eo
            on bp.profile_id = eo.profile_id
        left join onboarding_status as os
            on bp.profile_id = os.profile_id
        left join tags as tg
            on bp.profile_id = tg.profile_id
        left join personal_info as pi
            on bp.profile_id = pi.employee_id
        left join internal_employees as int_emp
            on bp.profile_id = int_emp.profile_id
        left join demo_profiles
            on bp.profile_id = demo_profiles.demo_profile_id
        left join mass_uploads as mass_uploads
            on bp.profile_id = mass_uploads.profile_id
        left join earned_wage_access_workers as ewa
            on bp.profile_id = ewa.profile_id
        left join organization_main_pocs as pocs
            on bp.profile_id = pocs.profile_id
        left join deel_expense_cards as dec
            on bp.profile_id = dec.profile_id
        left join last_contractor_paid_invoice as pp
            on bp.profile_id = pp.contractor_profile_id
)

select *
from final
