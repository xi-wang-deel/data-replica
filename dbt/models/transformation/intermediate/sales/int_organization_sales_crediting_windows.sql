--int_organization_sales_crediting_windows.sql
{{ config(
    materialized = 'view',
    schema = 'sales',
    tags = ['hourly']
  )
}}

{% set crediting_window_invoice_types = ('BENEFITS_ADMIN_FEE',
    'DEEL_PERCENTAGE_FEE', 'ENTITY_SETUP_SERVICE', 'EOR_DEPOSIT',
    'EOR_FIRST_PAYMENT', 'EOR_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES',
    'LEGAL_CONSULTING', 'LEGAL_EQUITY', 'MISSING_SAAS_FEE',
    'MOBILITY_OFFCYCLE', 'OFFICE_SOLUTION_SERVICE', 'PAYMENT', 'PEO', 'SHIELD_DEPOSIT',
    'SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'SHIELD_STANDALONE_MANAGEMENT_FEE', 'US_PAYROLL',
    'US_PAYROLL_FEE')
    %}

with payments as (

    select
        *,
        iff(contract_id in (-208, -207) or contract_type_main = 'ic', true, false) as ic_flag

    from
        {{ ref('base_invoices') }}
    where

        type in {{ crediting_window_invoice_types }}
        and paid_at is not null
        and status != 'failed'
        and is_parent_invoice = false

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
    --Some companies has more than one window with 180 days without any payment. For cases like this, we are adding this qualify to bring the most recent one
    qualify row_number() over (partition by organization_id order by first_payment_or_deposit desc) = 1
),

first_prod_payments as ( -- used to identify the first invoice payments for IC and non IC products 

    select
        nbw.organization_id,
        nbw.first_payment_or_deposit,
        min(iff(p.ic_flag, p.paid_at, null)) as ic_first_payment_or_deposit,
        min(iff(not p.ic_flag, p.paid_at, null)) as non_ic_first_payment_or_deposit

    from org_new_biz_window as nbw

        inner join payments as p
            on
                nbw.organization_id = p.organization_id
                and nbw.first_payment_or_deposit <= p.paid_at
    group by 1, 2
),

salesforce_enrichment as (
    -- use this for boh=t account onwer segment and team as well sa the exception days 
    select
        account_name,
        account_id,
        organization_id,
        account_owner_team,
        account_owner_segment,
        case
            when account_owner_segment in ('ENT', 'STRATEGIC', 'ENT;MM;SMB', 'ALL')
                then 180
            when account_owner_segment in ('MM', 'MM;SMB')
                then 120
            when
                account_owner_segment = 'SMB'
                and upper(account_owner_team) in (
                    'SALES NAM',
                    'SALES UKI',
                    'SALES DACH',
                    'SALES NORDICS',
                    'SALES FRANCE',
                    'SALES ISRAEL',
                    'SALES UAE',
                    'SALES KOREA',
                    'SALES CHINA',
                    'SALES HONG KONG',
                    'SALES ANZ'
                )
                then 60
            when account_owner_segment in ('SMB', 'Scale')
                then 90
        end as standard_crediting_window_length_days,
        case
            when account_owner_segment in ('MM', 'MM;SMB') and account_owner_team not like 'LATAM'
                then 180
            when account_owner_segment in ('SMB', 'Scale') and account_owner_team not like 'LATAM'
                then 90 -- only extending the IC crediting window for smb & mm
            else 0
        end as ic_crediting_window_length_days,
        coalesce(crediting_window_exception_days, 0) as sf_crediting_window_exception_days

    from
        {{ ref('int_organization_salesforce') }}
),

final as (

    select
        fpp.organization_id,
        se.account_id,
        se.account_owner_segment,
        se.account_owner_team,
        se.sf_crediting_window_exception_days,
        (se.standard_crediting_window_length_days + se.sf_crediting_window_exception_days) as st_window_length_days,
        (se.ic_crediting_window_length_days + se.sf_crediting_window_exception_days) as ic_window_length_days,
        fpp.first_payment_or_deposit::date as all_crediting_window_start,
        fpp.ic_first_payment_or_deposit::date as ic_crediting_window_start,
        fpp.non_ic_first_payment_or_deposit::date as non_ic_crediting_window_start,

        dateadd(
            day,
            st_window_length_days,
            all_crediting_window_start
        ) as all_crediting_window_end,

        dateadd(
            day,
            ic_window_length_days,
            ic_crediting_window_start
        ) as ic_crediting_window_end,

        dateadd(
            day,
            st_window_length_days,
            non_ic_crediting_window_start
        ) as non_ic_crediting_window_end,

        case
            when (all_crediting_window_start < '2024-08-01' or se.ic_crediting_window_length_days = 0) then all_crediting_window_start -- the extended IC crediting window kicks in from 1st aug 2024
            when ic_crediting_window_start < non_ic_crediting_window_start then ic_crediting_window_start
            when ic_crediting_window_start > non_ic_crediting_window_start then non_ic_crediting_window_start
            when ic_crediting_window_start is not null then ic_crediting_window_start
            else non_ic_crediting_window_start
        end as crediting_window_start,

        case -- this will have the extenion_days added to it once that field is available in salesforce 
            when (all_crediting_window_start < '2024-08-01' or se.ic_crediting_window_length_days = 0) then all_crediting_window_end
            when non_ic_crediting_window_start > ic_crediting_window_end or non_ic_crediting_window_start is null then ic_crediting_window_end
            else non_ic_crediting_window_end
        end as crediting_window_end


    from first_prod_payments as fpp

        left join salesforce_enrichment as se
            on fpp.organization_id = se.organization_id
)

select * from final
