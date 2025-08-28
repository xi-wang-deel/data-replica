-- int_organization_sales_crediting_windows
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
  )
}}

{% set crediting_window_invoice_types = ('BENEFITS_ADMIN_FEE',
    'DEEL_PERCENTAGE_FEE', 'ENTITY_SETUP_SERVICE', 'EOR_DEPOSIT',
    'EOR_FIRST_PAYMENT', 'EOR_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES',
    'LEGAL_CONSULTING', 'LEGAL_EQUITY', 'MISSING_SAAS_FEE',
    'OFFICE_SOLUTION_SERVICE', 'PAYMENT', 'PEO', 'SHIELD_DEPOSIT',
    'SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'SHIELD_STANDALONE_MANAGEMENT_FEE', 'US_PAYROLL',
    'US_PAYROLL_FEE', 'ENGAGE_PLUGINS', 'DEEL_IT_SERVICE',
    'DEEL_ATS', 'DEEL_WORKFORCE_PLANNING', 'ENTITY_MANAGEMENT_PLATFORM')
    %}

with payments as (

    select
        i.*,
        iff(i.contract_id in (-208, -207, -221) or i.contract_type_main = 'ic', true, false) as ic_flag,
        iff(i.contract_id in (-230, -243), true, false) as bc_flag, -- picking out ic & background check invoices to be used in the window logic
        iff(i.status = 'processing', datediff(day, i.paid_at, current_date), null) as time_in_processing,
        i.type = 'GLOBAL_PAYROLL_FEES' as gp_flag,
        i.type = 'ENGAGE_PLUGINS' as eng_flag,
        i.type in ('ENGAGE_PLUGINS', 'DEEL_ATS', 'DEEL_WORKFORCE_PLANNING', 'ENTITY_MANAGEMENT_PLATFORM') as deelhr_flag
    from
        {{ ref('int_child_invoices') }} as i

        left join {{ ref('int_hourly_report') }} as hr
            on
                i.invoice_id = hr.invoice_id
                and hr.type = 'gp_payroll_connect_fee'

    where

        i.type in {{ crediting_window_invoice_types }}
        and i.paid_at is not null
        and i.status in ('paid', 'processing', 'pending')
        and i.is_parent_invoice = false
        and (time_in_processing is null or time_in_processing <= 15)
        and hr.invoice_id is null --removing payroll connect invoices 
),

all_org_payments as ( --This CTE is ued to identify the last papyments for an org - it's used later to restart the crediting window after no payments for 180days+. It will group by month the firstand last payment made for a given org. The lag will show the last payment of the previous month
    select
        organization_id,
        date_trunc('month', paid_at::date) as paid_month,
        min(paid_at) as first_payment_or_deposit,
        max(paid_at) as last_payment_or_deposit,
        lag(last_payment_or_deposit) over (partition by organization_id order by paid_month) as lag_payment_or_deposit
    from payments
    group by 1, 2
),

org_new_biz_window as (--Here we'll define how many days since last payment/deposit, we'll use this to determine the new business window start date as either the first payment
    --of a given org or the first payment when a org returns to pay after 180 days since the last payment
    select
        organization_id,
        first_payment_or_deposit,
        last_payment_or_deposit,
        datediff(
            'day',
            lag_payment_or_deposit,
            first_payment_or_deposit
        ) as days_since_last_payment_or_deposit

    from all_org_payments
    having
        days_since_last_payment_or_deposit >= 180
        or days_since_last_payment_or_deposit is null -- it will be null if a company never got a period of 180 days without payment
),

first_prod_payments as ( -- used to identify the first invoice payments for IC and non IC products

    select
        nbw.organization_id,
        nbw.first_payment_or_deposit,
        min(iff(p.ic_flag, p.paid_at, null)) as ic_first_payment_or_deposit,
        min(iff(not p.ic_flag and not p.bc_flag, p.paid_at, null)) as non_ic_bc_first_payment_or_deposit, -- background checks are skewing the crediting window start as they are often bought at the same time as IC
        min(iff(not p.ic_flag, p.paid_at, null)) as non_ic_first_payment_or_deposit,
        min(iff(p.gp_flag, p.paid_at, null)) as gp_first_payment,
        min(iff(p.eng_flag, p.paid_at, null)) as eng_first_payment,
        min(iff(p.deelhr_flag, p.paid_at, null)) as deelhr_first_payment
    from org_new_biz_window as nbw

        inner join payments as p
            on
                nbw.organization_id = p.organization_id
                and nbw.first_payment_or_deposit <= p.paid_at
    group by 1, 2
),

salesforce_enrichment as (
    -- use this for both account onwer segment and team as well sa the exception days
    select
        account_name,
        account_id,
        organization_id,
        account_owner_segment,
        account_owner_sub_segment,
        case
            when account_owner_segment in ('ENT', 'STRATEGIC', 'ENT;MM;SMB', 'ALL')
                then 180
            when account_owner_segment in ('MM', 'MM;SMB')
                then 120
            when
                account_owner_segment = 'SMB'
                and upper(account_owner_sub_region) in (
                    'NAM',
                    'UKI',
                    'DACH',
                    'NORDICS',
                    'FRANCE',
                    'ISRAEL',
                    'UAE',
                    'KOREA',
                    'ANZ',
                    'BENELUX'
                )
                then 60
            when account_owner_segment in ('SMB', 'Scale')
                then 90
        end as standard_crediting_window_length_days,
        case
            when account_owner_segment in ('MM', 'MM;SMB') and account_owner_region != 'LATAM'
                then 180
            when account_owner_segment in ('SMB', 'Scale') and account_owner_region != 'LATAM'
                then 90 -- only extending the IC crediting window for smb & mm
            else 0
        end as ic_crediting_window_length_days,
        case
            when account_owner_segment in ('ENT', 'STRATEGIC', 'ENT;MM;SMB', 'ALL')
                then 3600 -- Evergreen window for ENT, proxying with 10 years
            when account_owner_segment in ('MM', 'MM;SMB')
                then 360 -- 12 months window for MM
            when account_owner_segment in ('SMB', 'Scale')
                then 270 -- 9 months window for SMB
        end as gp_eng_crediting_window_length_days,
        coalesce(crediting_window_exception_days, 0) as sf_crediting_window_exception_days
    from
        {{ ref('int_organization_salesforce') }}
),

window_working as (

    select
        fpp.organization_id,
        se.account_id,
        se.account_owner_segment,
        se.account_owner_sub_segment,
        sud.sales_role = 'GWC' as is_gwc,
        se.sf_crediting_window_exception_days,
        se.standard_crediting_window_length_days,
        se.ic_crediting_window_length_days,
        fpp.first_payment_or_deposit,
        iff(fpp.non_ic_bc_first_payment_or_deposit < fpp.non_ic_first_payment_or_deposit or fpp.non_ic_bc_first_payment_or_deposit is null, fpp.non_ic_bc_first_payment_or_deposit, fpp.non_ic_first_payment_or_deposit) as non_ic_or_bc_first_payment_or_deposit, -- needed for when there's no background checks or only background checks

        -- the below are used for when there's a gwc assigned to the account. We don't restart the credting window in this case, even if the org hasn't paid for >6 months
        first_value(fpp.first_payment_or_deposit)
            over (partition by fpp.organization_id order by fpp.first_payment_or_deposit asc)
            as first_payment_date,
        first_value(fpp.ic_first_payment_or_deposit)
            over (partition by fpp.organization_id order by fpp.ic_first_payment_or_deposit asc)
            as first_ic_payment_date,
        first_value(non_ic_or_bc_first_payment_or_deposit)
            over (partition by fpp.organization_id order by non_ic_or_bc_first_payment_or_deposit asc)
            as first_non_ic_or_bc_payment_date,
        first_value(fpp.gp_first_payment)
            over (partition by fpp.organization_id order by fpp.gp_first_payment asc)
            as first_gp_payment_date,
        first_value(fpp.eng_first_payment)
            over (partition by fpp.organization_id order by fpp.eng_first_payment asc)
            as first_eng_payment_date,
        first_value(fpp.deelhr_first_payment)
            over (partition by fpp.organization_id order by fpp.deelhr_first_payment asc)
            as first_deelhr_payment_date,

        -- if the account is not assigned to a gwc then we restart the crediting window when an org hasnt paid for >6 months
        iff(is_gwc, first_payment_date, fpp.first_payment_or_deposit)::date as all_crediting_window_start_date,
        iff(is_gwc, first_ic_payment_date, fpp.ic_first_payment_or_deposit)::date as ic_crediting_window_start_date,
        iff(is_gwc, first_non_ic_or_bc_payment_date, non_ic_or_bc_first_payment_or_deposit)::date as non_ic_bc_crediting_window_start_date,
        first_gp_payment_date::date as gp_crediting_window_start_date,
        first_eng_payment_date::date as eng_crediting_window_start_date,
        first_deelhr_payment_date::date as deelhr_crediting_window_start_date,

        (se.standard_crediting_window_length_days + se.sf_crediting_window_exception_days) as st_window_length_days,
        (se.ic_crediting_window_length_days + se.sf_crediting_window_exception_days) as ic_window_length_days,

        dateadd(
            day,
            st_window_length_days,
            all_crediting_window_start_date
        ) as all_crediting_window_end_date,

        dateadd(
            day,
            ic_window_length_days,
            ic_crediting_window_start_date
        ) as ic_crediting_window_end_date,

        dateadd(
            day,
            st_window_length_days,
            non_ic_bc_crediting_window_start_date
        ) as non_ic_bc_crediting_window_end_date,

        dateadd(
            day,
            se.gp_eng_crediting_window_length_days,
            gp_crediting_window_start_date
        ) as gp_crediting_window_end_date,

        dateadd(
            day,
            se.gp_eng_crediting_window_length_days,
            eng_crediting_window_start_date
        ) as eng_crediting_window_end_date,

        dateadd(
            day,
            se.gp_eng_crediting_window_length_days,
            deelhr_crediting_window_start_date
        ) as deelhr_crediting_window_end_date

    from first_prod_payments as fpp

        left join salesforce_enrichment as se
            on
                fpp.organization_id = se.organization_id

        left join {{ ref('int_salesforce_accounts_daily') }} as sad
            on
                se.account_id = sad.account_id
                and fpp.first_payment_or_deposit::date = sad.partition_date
        left join {{ ref('int_salesforce_users_daily') }} as sud
            on
                sad.account_owner_id = sud.user_id
                and fpp.first_payment_or_deposit::date = sud.partition_date
    -- this qualify is to remove the rows where an account has paid after not paying any invoice for 6 months
    qualify row_number() over (partition by fpp.organization_id order by fpp.first_payment_or_deposit desc) = 1
),

final as (
    select
        organization_id,
        account_id,
        account_owner_segment,
        account_owner_sub_segment,
        sf_crediting_window_exception_days,
        st_window_length_days,
        ic_window_length_days,
        all_crediting_window_start_date,
        ic_crediting_window_start_date,
        non_ic_bc_crediting_window_start_date,

        case
            when (all_crediting_window_start_date < '2024-08-01' or ic_crediting_window_length_days = 0) then all_crediting_window_start_date -- the extended IC crediting window kicks in from 1st aug 2024
            when ic_crediting_window_start_date < non_ic_bc_crediting_window_start_date then ic_crediting_window_start_date
            when ic_crediting_window_start_date > non_ic_bc_crediting_window_start_date then non_ic_bc_crediting_window_start_date
            when ic_crediting_window_start_date is not null then ic_crediting_window_start_date
            else non_ic_bc_crediting_window_start_date
        end as crediting_window_start,

        case
            when (all_crediting_window_start_date < '2024-08-01' or ic_crediting_window_length_days = 0) then all_crediting_window_end_date
            when
                non_ic_bc_crediting_window_start_date > ic_crediting_window_end_date or non_ic_bc_crediting_window_start_date is null
                then ic_crediting_window_end_date
            else non_ic_bc_crediting_window_end_date
        end as crediting_window_end,
        dateadd(day, -sf_crediting_window_exception_days, crediting_window_end) as crediting_window_end_original, -- this is needed for revops flows

        gp_crediting_window_start_date,
        gp_crediting_window_end_date,
        eng_crediting_window_start_date,
        eng_crediting_window_end_date,
        deelhr_crediting_window_start_date,
        deelhr_crediting_window_end_date

    from window_working
)

select * from final
